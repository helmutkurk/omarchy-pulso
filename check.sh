#!/bin/bash
# Validates the marketplace structure of this plugin repository (omarchy-plugin-marketplace rules).
cd "$(dirname "$0")" || exit 1
fail=0; err() { echo "FAIL: $*"; fail=1; }
for f in manifest.json README.md LICENSE preview.png Widget.qml Model.js; do [ -s "$f" ] || err "missing or empty $f"; done
python3 - <<'PY' || fail=1
import json, re, sys
ok = True
def bad(m):
    global ok; print("FAIL:", m); ok = False
try:
    m = json.load(open("manifest.json"))
except Exception as e:
    sys.exit(f"FAIL: manifest.json unreadable: {e}")
pid = m.get("id", "")
if not re.fullmatch(r"[a-z0-9]+(\.[a-z0-9][a-z0-9-]*)+", pid): bad("id must be lowercase, namespaced (e.g. io.github.user.name)")
if pid != "io.github.helmutkurk.pulso": bad("unexpected id " + pid)
if m.get("schemaVersion") != 1: bad("schemaVersion must be 1")
for k in ("name", "version", "author", "description", "kinds", "entryPoints"):
    if not m.get(k): bad("manifest lacks " + k)
if not re.fullmatch(r"\d+\.\d+\.\d+", str(m.get("version", ""))): bad("version must be semver")
for ep in (m.get("entryPoints") or {}).values():
    import os
    if not os.path.isfile(ep): bad("entry point missing: " + ep)
r = open("README.md").read().lower()
for word in ("install", "remov", "requirement", "synthetic"):
    if word not in r: bad("README lacks: " + word)
if "omarchy plugin add" not in r: bad("README lacks the install command")
if "mit license" not in open("LICENSE").read().lower(): bad("LICENSE is not MIT")
if open("preview.png","rb").read(8) != b"\x89PNG\r\n\x1a\n": bad("preview.png is not a PNG")
sys.exit(0 if ok else 1)
PY
# Forbidden patterns: download-to-shell, unpinned remote execution, writes to user config, other hosts.
if grep -nEi 'curl[^|]*\|[^|]*(sh|bash)|wget[^|]*\|[^|]*(sh|bash)|git clone|npx |pip install|eval ' Widget.qml Model.js README.md manifest.json; then err "forbidden pattern"; fi
if grep -nE '\.config/|shell\.json' Widget.qml Model.js; then err "plugin code touches user config"; fi
hosts=$(grep -ohE 'https?://[A-Za-z0-9.:-]+' Widget.qml Model.js | sort -u | grep -vE '^https?://127\.0\.0\.1(:[0-9]+)?$')
[ -z "$hosts" ] || err "non-local URL in code: $hosts"
if grep -rnE '/home/[a-z]|@gmail|@[a-z]+\.(com|de)' --include='*' . 2>/dev/null | grep -v '^./check.sh'; then err "personal path or address"; fi
node --test Model.test.js >/dev/null 2>&1 || err "Model.test.js fails"
[ $fail -eq 0 ] && echo "OK: marketplace structure checks passed"
exit $fail
