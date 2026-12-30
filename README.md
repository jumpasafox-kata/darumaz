# Darumaz

Darumaz is the Blood-language port of Daruma, a microtonal tracker sequencer.
It is a native desktop app built with Blood's `pkg/ui`, plus a command-line
core. Its package, namespace and app name are `darumaz`.

Darumaz lives in its own repository so the Blood code can grow apart from the
main Daruma app (TypeScript, Tauri and a Rust audio host):
[jumpasafox-kata/daruma](https://github.com/jumpasafox-kata/daruma).

## What it does

- **Tuning engine**: 1..64 EDO, historical scales (Just major, Quarter-comma
  meantone, Bohlen–Pierce 13-ED3) and scales from Sevish's tunings pack
  (Porcupine[7] 22 TET, 10 ED3, 10 EDphi).
- **Chordomat**: 17 chord shapes, spelling, inversions, open spread and
  readouts; the window writes chords at quarter-note length and the CLI takes
  `--length` for other lengths.
- **Snail Keys**: the three-lap key set for the current tuning, with dark keys,
  period markers and origin stepping.
- **Tracker**: pattern stepping, BPM and speed, track mute and solo, a row grid
  with cell selection, note stepping and cell clear.
- **Song model**: reads and writes Daruma's `.drmi` project JSON. The CLI
  `chord` command patches one cell in place and keeps every field the Blood
  model does not track (effects, sends, samples).
- **Renderer**: 16-bit stereo WAV at 44.1 kHz, with a reduced version of the
  app's synth (oscillator, lowpass voice filter, `filtermangler` insert stages,
  ADSR, track gain and pan, mono sends to four return buses, master gain).

The window is 1120 × 780 and has four tabs:

- **Tracker**: pattern grid and cell editor.
- **Chordomat**: shape picker, root, inversion, open voicing, note spelling and
  mood readout, and a button that writes the voiced chord into the selected
  cell at a quarter-note length.
- **Snail Keys**: three laps of keys in spiral order, drawn as a grid. Red keys
  are the dark keys; `*` marks a new period. Click a key to set the Chordomat
  root, or use the origin buttons.
- **Tuning**: EDO buttons and step controls, the historical and Sevish scales,
  and a note-name and cents readout (the first 24 keys of the period when the
  tuning has more than 24).

Open and Save use `~/Darumaz.drmi`. Render WAV and Play use `~/Darumaz.wav`.
On macOS, Play starts `afplay` in the background and Stop ends it.

## Differences from Daruma

Darumaz is a smaller second implementation, not a full copy of Daruma:

- Snail Keys is a flat grid in spiral key order, not the curved spiral.
- The Tuning readout lists at most 24 keys of a period.
- Open, Save, render and playback use fixed paths in the home folder; there are
  no file dialogs.
- The renderer simplifies the app's Plaits voices: saw, square, pulse,
  triangle and sine are classic oscillators, noise is deterministic white
  noise, FM is two-operator sine FM, and super is four detuned saws.
- It does not support kijambiya filter banks and their gates, sidechain
  ducking, hosted plugins, the app's Plaits voice models, vector shapes, sample
  zones, the modulation matrix, VCA groups, audio tracks and video, comb and
  ladder filter types (they fall back to lowpass), or the output trim and
  limiter. These devices are ignored when a project is read, and a `to_drmi`
  round trip drops switched-off and unsupported insert devices.
- The Tauri app, web UI, native Rust audio host and installer packaging for
  those stay in the main Daruma repository.

## Requirements

- macOS 11 or newer for the app bundle (the installer uses `codesign`,
  `plutil` and `ditto`).
- The Blood 0.0.27 toolchain, with `blood` on `PATH`.
- Xcode Command Line Tools, because the `ui` package compiles native C.

`blood/package.lock` pins the Blood dependencies (`ui`, `ui.app` and their
transitive packages) to a commit of `anomalyco/blood`.

## Build and test

```
cd blood
blood check && blood lint
blood test                                             # 48 tests
blood build darumaz.gui.main -o ../darumaz             # native Darumaz window
blood build darumaz.main -o ../darumaz-cli             # command-line core
```

Run the window with `./darumaz`, or the CLI with `./darumaz-cli help`.

## Install on macOS

```
sh install.sh
```

The script builds the window and CLI, installs `Darumaz.app` in `/Applications`
with the red icon (`Darumaz.icns`), and copies the CLI to
`~/.local/bin/darumaz`. The bundle identifier is `com.roseaudio.darumaz`. The
bundle is ad-hoc signed for local use.

- `sh install.sh "$HOME/Applications"` installs the app in another folder.
- `BLOOD_CLI_DEST=/some/path sh install.sh` changes where the CLI goes.
- When installing into `/Applications`, the script removes the old
  `Daruma in Blood.app` bundle and the old `daruma-blood` CLI.

## Command-line examples

```
./darumaz-cli tune 31                                  # one octave of 31-EDO
./darumaz-cli chords --edo 31 --root 124               # Chordomat readouts
./darumaz-cli spiral 12 --keys                         # Snail Keys
./darumaz-cli demo song.drmi --edo 31                  # write a demo project
./darumaz-cli chord examples/demo-31edo.drmi out.drmi --shape maj7 --pattern 0 --row 2 --track 1 --length 2
./darumaz-cli inspect examples/demo-31edo.drmi        # project summary
./darumaz-cli render examples/demo-31edo.drmi song.wav --seconds 0
```

`--seconds 0` renders the whole order. `examples/demo-31edo.drmi` is a small
31-EDO demo project made by the same Blood code.

## Layout

- `blood/gui.blood`: the native `pkg/ui` window (Tracker, Chordomat, Snail Keys,
  Tuning) and message handling.
- `blood/main.blood`: the `darumaz` command-line tool.
- `blood/chords.blood`: Chordomat shapes, voicing, spelling and Snail Keys keys.
- `blood/tuning.blood`: EDO, scales, cents and note names.
- `blood/song.blood`: `.drmi` model, demo song, file conversion.
- `blood/render.blood`: WAV renderer and synthesis.
- `blood/package.blood`, `blood/package.lock`: Blood package manifest and lock.
- `blood/darumaz.ico`: Windows executable icon named by `blood/package.blood`.
- `assets/Darumaz.icns`, `assets/Darumaz.ico`: the red Darumaz icon, copied from
  the main Daruma repository's `brand/DarumaBlood.*` art.
- `install.sh`: macOS app and CLI installer.

## License

GPL-3.0-or-later. See `LICENSE`. Darumaz is by Rose and Daruma contributors.
