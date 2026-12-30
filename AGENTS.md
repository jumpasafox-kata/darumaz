# Darumaz

Darumaz is the Blood-language port of Daruma, kept in its own repository so the
Blood code can change apart from the Tauri app.

- `blood/` is a Blood package. Run `blood guide` for syntax, `blood check`,
  `blood lint` and `blood test` after edits. Do not use `let mut`; write
  explicit `pub`/`priv`, `fails { }` and `provide`.
- `blood/gui.blood` is the native `pkg/ui` window; `blood/main.blood` is the
  `darumaz` CLI; `chords.blood`, `tuning.blood`, `sevish.blood`,
  `notations.blood`, `song.blood`, `euclid.blood`, `vector.blood`, `host.blood`,
  `render.blood` and the generated 79-theme `themes.blood` module are the core.
- `assets/Darumaz.icns` and `assets/Darumaz.ico` are copies of the red
  `DarumaBlood` art from the main Daruma repository (`brand/DarumaBlood.*`).
  The main repo's `brand/tools/build.py` is the source of that art; do not edit
  the icon copies by hand.
- `install.sh` builds and installs `Darumaz.app` and the `darumaz` CLI on macOS.
