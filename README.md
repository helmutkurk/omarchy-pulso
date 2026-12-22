# Pulso for Omarchy

![Pulso bar widget and popup, rendered on synthetic data](preview.png)

*The preview was rendered from this widget against synthetic data (invented frames in a throw-away
database); the three estimates shown are invented placeholders for the screenshot, not measurements.*

A top-bar button for [Omarchy](https://omarchy.org) that shows the state of a WHOOP 5.0 strap synced
by [Pulso](https://github.com/helmutkurk/pulso), a local-first, open-source health dashboard. Not
affiliated with WHOOP.

- The icon is the Pulso pulse line: accent colour while the strap is live, connecting or syncing;
  urgent colour on error; amber when the last complete sync is over 24 h old. The tooltip names the
  exact state.
- Optional recovery percentage beside the icon (setting `showRecovery`, default on).
- Click opens a popup (in Spanish) with recovery, day strain and sleep performance rings (stored,
  experimental estimates, never diagnoses), the last six hours of stored heart rate, a
  «Buscar pulsera» button (one short vibration), wrist on/off as of the last sync, battery, last and
  next sync, and «Abrir Pulso» / «Sincronizar ahora» buttons. Middle click opens the app.

## Requirements

- Omarchy with the shell plugin system (`omarchy plugin`).
- The **Pulso app** from <https://github.com/helmutkurk/pulso>, installed and running locally, with
  its API on `127.0.0.1:8765`. The widget shows an explicit "unavailable" state without it.
- The `pulso` command in `PATH` or `~/.local/bin` (only used by «Abrir Pulso»).

## Install

```bash
omarchy plugin add https://github.com/helmutkurk/omarchy-pulso.git --enable
```

The command asks for confirmation, installs the plugin into your plugin folder and enables it. It
does not edit your existing configuration apart from the plugin entry that `--enable` adds to your
bar layout; move it with `omarchy bar move io.github.helmutkurk.pulso --section right`.

## Remove

```bash
omarchy plugin disable io.github.helmutkurk.pulso
omarchy plugin remove io.github.helmutkurk.pulso
```

Removing the plugin does not touch the Pulso app or its data.

## Privacy and safety

- The widget only talks to the Pulso API on `127.0.0.1:8765` (JSON over HTTP, on your machine).
  There is no other network access, no telemetry and no account.
- It has no strap access of its own. Bluetooth is handled solely by the Pulso app. The two buttons
  call that local API: «Sincronizar ahora» requests a sync and «Buscar pulsera» one existing short
  vibration pattern; both need a click and a confirmation where relevant.
- It reads no files besides the answers of the local API (the API itself reports the watcher's
  `live.json` state).
- It never downloads or executes remote code.

## Development

```bash
node --test Model.test.js   # pure logic tests
./check.sh                  # marketplace structure checks
```

The widget is developed in the Pulso repository (`packaging/omarchy/io.github.helmutkurk.pulso`);
this repository is the published copy.

## Licence

MIT, see `LICENSE`.
