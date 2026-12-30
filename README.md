# Darumaz

Darumaz is the Blood-language port of Daruma, a microtonal tracker sequencer.
It is a native desktop app built with Blood's `pkg/ui`, plus a command-line
core. Its package, namespace and app name are `darumaz`.

Darumaz lives in its own repository so the Blood code can grow apart from the
main Daruma app (TypeScript, Tauri and a Rust audio host):
[jumpasafox-kata/daruma](https://github.com/jumpasafox-kata/daruma).

## What it does

- **Tuning engine**: 1..64 EDO, Scala `.scl` import/export, Scala `.kbm`
  keyboard maps, all 90 scales and 9 keyboard maps of Sevish's Tunings Pack v1.1
  embedded as text, 22 EDO presets, 7 historic tuning systems, 8 maqamat and
  all 21 Daruma notations (Names, Glyphs, Hex, I Ching, Maqam, Arabic, Farsi,
  Russian, Chinese, Japanese, Korean, French, Spanish, Inuktitut, Runic, Ogham,
  Old Hungarian, Coptic, Gothic, Sargam, Jianpu).
- **Chordomat**: 17 chord shapes, spelling, inversions, open spread and
  readouts; the window writes chords at quarter-note length and the CLI takes
  `--length` for other lengths.
- **Snail Keys**: the curved spiral for the current tuning, with dark keys,
  hover readouts, clickable keys and origin stepping.
- **Tracker**: pattern stepping, new and duplicated patterns, rows -/+4, order
  slot chips with add and drop, BPM and speed, track mute and solo, a row grid
  with cell selection, note stepping, clear, and quick effect-command presets
  (codes such as `0F0`; stored and saved, not performed by the renderer yet).
- **Song model**: reads and writes Daruma's `.drmi` project JSON, including
  effect commands, sends, returns, swing, tempo lane and keyboard maps. Saves
  and `chord` keep every field the Blood model does not edit: samples, zones,
  clips, audio lanes, video, plugin slots and state, vector shapes, Plaits
  models, modulation matrices, VCA data and extra fx.
- **Full engine bridge**: when `edo-host` is present (bundled in `Darumaz.app`
  on Apple Silicon, or found in the Daruma app), Render WAV, Play and
  `--engine host` render with Daruma's native engine: Plaits voices, Sternmull
  vector shapes, samples and zones, audio clips on lanes 17/18/19, hosted AU,
  CLAP and VST3 plugins with saved state, modulation matrices, filtermangler
  inserts, returns, lane faders and VCA gains.
- **Fallback renderer**: 16-bit stereo WAV at 44.1 kHz when `edo-host` is not
  found, with a reduced synth (oscillator, lowpass voice filter, ADSR, track
  gain and pan, mono sends to four return buses, master gain).

The window is 1120 × 780 and has ten tabs: Pattern, Scroll, Arranger,
Mixer, Chords, Snail, Tuning, Sound, Rhythm and Studio. It carries all 79
Daruma themes (12 Daruma palettes starting with Sumi, plus 67 Renoise themes);
the chosen theme is saved in `~/Darumaz.theme`. The toolbar opens four windows
over the tabs: Preferences (theme picker, palette swatch, engine and host
status, panel restore), Guide (seven workflow steps and a quick reference),
Piano Keys (two octaves of the current tuning with octave, velocity, Hold,
Clear and Write held chord; click a key to write the selected cell) and Export
(project summary, paths, engine and Save/Render/Play). Its side panels collapse:
Chordomat's Chord shapes, Tuning's Tuning library and Sound's instrument list
fold to slim strips at the left (one shared left-panel state), and Pattern's
Inspector, Scroll's Track instrument and Snail Keys' Key info fold to slim
strips at the right (one shared right-panel state). Each panel has a Hide button
and each strip has a button that restores the panel. The toolbar has Undo and
Redo for song and Euclid edits (50 states); opening a project or starting a new
demo clears the history.

- **Pattern** (the tracker): pattern stepping, new and duplicated patterns,
  rows -/+4, order slot chips with add and drop, BPM and speed, track mute and
  solo, a row grid with cell selection, note stepping, clear, and quick
  effect-command presets (codes such as `0F0`; stored and saved, not performed
  by the renderer yet).
- **Scroll** (Piano Scroll): a canvas piano-roll of the current pattern with
  pitch guides, beat guides, note and chord bars coloured by track, a velocity
  strip, a selected-row cursor and click-to-select row and track.
- **Arranger**: the order list with Pick, move left, move right and remove per
  slot, add current/drop last, BPM/Speed/Swing, and a timeline canvas with
  pattern blocks, clip lane, video lane (starting at the video's `startRow`)
  and tempo markers, plus an audio clip list with gain controls and counts of
  lanes, clips and automation curves.
- **Mixer**: master fader, swing, per-track fader, pan, four post-fader sends
  A–D, mute, solo, VCA group assignment, voices, per-track swing override and
  solo-safe; four return buses with gain, pan, cutoff and resonance; VCA group
  faders; audio lane faders and mutes; and Add instrument in the header.
- **Chords**: shape picker, root, inversion, open voicing, note spelling
  (cycles through all 21 notations) and mood readout, and a button that writes
  the voiced chord into the selected cell at a quarter-note length.
- **Snail Keys**: the actual curved Archimedean spiral, drawn on a canvas with
  one piano-like key per degree of the current tuning. It shows up to three laps
  (an octave per lap), capped at 96 keys. Hovering a key outlines it and reads
  its note, degree, cents and frequency; clicking a key sets the Chordomat root.
  Origin buttons move the window along the spiral, and Previous key / Next key
  step the root. The Key info side panel collapses to a slim Info strip.
- **Tuning**: a 127-tuning library (22 EDO presets, 7 historic systems, 8
  maqamat, all 90 Sevish scales grouped by category), a keyboard map selector,
  all 21 notations, and a note-name and cents grid for every key of the period.
  Repeated pitch entries in nine measured World Scales files are collapsed to
  one step.
- **Sound**: instrument list with New, Duplicate and Remove; oscillator vs
  sample-zone source; eight legacy waveforms; the 24 Plaits engines with
  harmonics, timbre, morph, aux, LPG decay and colour; ADSR, cutoff, resonance,
  gain and pan; legacy FM ratio and index; glide ticks and mono; all 15 vector
  shapes with each shape's own parameter count (6–10), labels, ranges, steps and
  defaults; and readouts for inserts, sampler zones, plugin slots, modulation
  and automation. Changing the vector shape loads that shape's defaults. Model
  and vector edits save into the raw instrument; glide and mono are saved but
  not rendered by `edo-host` yet.
- **Rhythm**: the Euclid generator. Lines carry track, pulses, steps, rotation,
  note and velocity; seeded lines make a 5/8, 3/8 and 7/16 polyrhythm; figure
  and pattern previews update live; Fill pattern writes each line's onsets into
  its own track.
- **Studio**: eight subtabs. Timing edits the selected cell's micro offset and
  gate and lists timed cells; Audio edits lane gain/mute and saved clip start,
  length, gain, pitch and stretch; Load shows engine, host, paths and data
  counts; Routing builds a patch graph from the mixer, lists its nodes and
  edges, edits edge gain and edits track sends; Control lists saved MIDI
  bindings and the control map; Tempo & groove edits base BPM, swing, tempo-lane
  points (add at cursor, row, BPM, remove) and per-track swing; Duplicator
  describes the stack and chase rules; Score shows the order, tempo marks and a
  per-track score preview of the current pattern.

Open and Save use `~/Darumaz.drmi`. Render WAV and Play use `~/Darumaz.wav`.
When `edo-host` is found, Render WAV and Play use the full native engine and
render at 48 kHz; without it they fall back to the Blood renderer at 44.1 kHz.
On macOS, Play starts `afplay` in the background and Stop ends it.

## Differences from Daruma

Darumaz uses its own Blood window and, when `edo-host` is installed, the same
native engine for audio:

- Snail Keys draws its spiral on a canvas: the Key info side panel carries the
  note names, cents and frequency, and lap starts are amber dots without lap
  numbers.
- Open, Save, render and playback use fixed paths in the home folder; there are
  no file dialogs.
- Tracker step effects (arpeggio, slides, vibrato, fades, filter commands) are
  read, saved and editable, but neither renderer performs them yet.
- The window does not play the reference video. Audio recording/punch,
  sampler/keyboard-map editing, clip creation/trimming, track freeze controls,
  automation curve drawing, live MIDI input and MIDI-learn arming, MIDI
  import/export, SVG/PDF score export, the plugin browser, the learnable
  shortcut editor, duplicator stack editing and the chase switch, text fields
  for song/track names, and PolyMetatron's seeded generator are not in the
  Blood window. The remaining Tauri windows are not ported as separate windows:
  tuning/scale editor, Save As, Help, Drift, MIDI take, plugin manager,
  parameter assignment, PolyMetatron generator, chord library, automation canvas
  and native plugin editors. Studio Routing edits the saved patch graph, but
  `edo-host` still renders the fixed mixer.
- Pattern automation curves are kept across save/load, copied by pattern
  duplicate and counted in Arranger and Sound, but not drawn or rendered.
  Track swing overrides, solo-safe, glide and mono are saved but not passed to
  `edo-host`.
- The host bridge sends filtermangler insert stages, but kijambiya filter banks
  and gates, sidechain ducking, plugin effects on inserts, the modular audio
  routing graph and automation lanes are kept in the project but not rendered.
  Comb and ladder filter types fall back to lowpass in the fallback renderer.
- The fallback Blood renderer simplifies Plaits voices: saw, square, pulse,
  triangle and sine are classic oscillators, noise is deterministic white
  noise, FM is two-operator sine FM, and super is four detuned saws.
- The Tauri window, web UI and native Rust source stay in the main Daruma
  repository; `assets/edo-host-macos-arm64` bundles the built host for Apple
  Silicon Macs.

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
blood test                                             # 82 tests
blood build darumaz.gui.main -o ../darumaz             # native Darumaz window
blood build darumaz.main -o ../darumaz-cli             # command-line core
```

Run the window with `./darumaz`, or the CLI with `./darumaz-cli help`.

## Install on macOS

```
sh install.sh
```

The script builds the window and CLI, installs `Darumaz.app` in `/Applications`
with the red icon (`Darumaz.icns`), bundles `edo-host` when available, and
copies the CLI to `~/.local/bin/darumaz`. The bundle identifier is `com.roseaudio.darumaz`. The
bundle is ad-hoc signed for local use.

- `sh install.sh "$HOME/Applications"` installs the app in another folder.
- `BLOOD_CLI_DEST=/some/path sh install.sh` changes where the CLI goes.
- When installing into `/Applications`, the script removes the old
  `Daruma in Blood.app` bundle and the old `daruma-blood` CLI.

## Command-line examples

```
./darumaz-cli tune 31                                  # one octave of 31-EDO
./darumaz-cli tunings                                  # all 90 Sevish scales
./darumaz-cli tunings --category "World Scales"        # one pack category
./darumaz-cli kbms                                     # the 9 Sevish .kbm maps
./darumaz-cli tune --scale "10 ED3"                    # play a Sevish scale
./darumaz-cli tune --scale "Chopi Xylophone" --kbm "7 on white"
./darumaz-cli tune --scl myscale.scl                   # any Scala .scl file
./darumaz-cli tune --scale "10 ED3" --notation jianpu  # any of the 21 notations
./darumaz-cli scl "Porcupine[7]" porc.scl              # export a scale as .scl
./darumaz-cli kbm "Chopi Xylophone" chopi.kbm          # export a map as .kbm
./darumaz-cli chords --edo 31 --root 124               # Chordomat readouts
./darumaz-cli spiral 12 --keys                         # Snail Keys
./darumaz-cli demo song.drmi --edo 31                  # write a demo project
./darumaz-cli chord examples/demo-31edo.drmi out.drmi --shape maj7 --pattern 0 --row 2 --track 1 --length 2
./darumaz-cli inspect examples/demo-31edo.drmi        # project summary
./darumaz-cli render examples/demo-31edo.drmi song.wav --seconds 0
./darumaz-cli render examples/demo-31edo.drmi song.wav --engine host  # full edo-host engine
./darumaz-cli render examples/demo-31edo.drmi stem.wav --track 1  # one track as a stem
```

`--seconds 0` renders the whole order. `examples/demo-31edo.drmi` is a small
31-EDO demo project made by the same Blood code.

## Layout

- `blood/gui.blood`: the native `pkg/ui` window (Tracker, Chordomat, Snail Keys,
  Tuning) and message handling.
- `blood/main.blood`: the `darumaz` command-line tool.
- `blood/chords.blood`: Chordomat shapes, voicing, spelling and Snail Keys keys.
- `blood/tuning.blood`: EDO, scales, Scala `.scl`/`.kbm`, cents and note names.
- `blood/sevish.blood`: the 90 embedded Sevish `.scl` scales and 9 `.kbm` maps.
- `blood/notations.blood`: the 21 notations, historic tuning systems and maqamat.
- `blood/song.blood`: `.drmi` model, demo song, file conversion.
- `blood/render.blood`: WAV renderer and synthesis.
- `blood/package.blood`, `blood/package.lock`: Blood package manifest and lock.
- `blood/darumaz.ico`: Windows executable icon named by `blood/package.blood`.
- `assets/Darumaz.icns`, `assets/Darumaz.ico`: the red Darumaz icon, copied from
  the main Daruma repository's `brand/DarumaBlood.*` art.
- `install.sh`: macOS app and CLI installer.

## License

GPL-3.0-or-later. See `LICENSE`. Darumaz is by Rose and Daruma contributors.
