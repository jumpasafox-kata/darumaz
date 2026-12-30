#!/bin/sh
# Build Darumaz and install it on this Mac.
#
#   sh install.sh
#   sh install.sh "$HOME/Applications"
#   BLOOD_CLI_DEST=/some/path sh install.sh
#
# The app bundle goes to /Applications by default (or the directory given as
# $1). It holds the compiled native Darumaz window (Blood `pkg/ui`), the red
# Darumaz icon (assets/Darumaz.icns, installed as Darumaz.icns) and a standard
# Info.plist. The command-line core is installed as `darumaz` in ~/.local/bin
# (override with BLOOD_CLI_DEST) so `darumaz tune 31` and friends work in a
# shell.
set -eu

ROOT=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
cd "$ROOT"
VERSION=$(sed -n 's/^[[:space:]]*version:[[:space:]]*"\([^"]*\)".*/\1/p' blood/package.blood | head -1)
[ -n "$VERSION" ] || { echo "install.sh: cannot read the version from blood/package.blood" >&2; exit 1; }
DEST="${1:-/Applications}"
APP="$DEST/Darumaz.app"
CLI_DEST="${BLOOD_CLI_DEST:-$HOME/.local/bin}"
ICON_SRC="$ROOT/assets/Darumaz.icns"

if [ "$(uname -s)" != "Darwin" ]; then
  echo "install.sh: this installer builds the macOS app bundle; run it on macOS" >&2
  exit 1
fi
if ! command -v blood >/dev/null 2>&1; then
  echo "install.sh: the blood toolchain (0.0.27 or newer) is not on PATH" >&2
  exit 1
fi
if [ ! -f "$ROOT/blood/package.blood" ]; then
  echo "install.sh: blood/package.blood is missing" >&2
  exit 1
fi
if [ ! -f "$ICON_SRC" ]; then
  echo "install.sh: assets/Darumaz.icns is missing" >&2
  exit 1
fi

STAGE=$(mktemp -d)
trap 'rm -rf "$STAGE"' EXIT HUP INT TERM
B="$STAGE/Darumaz.app"
mkdir -p "$B/Contents/MacOS" "$B/Contents/Resources"
printf 'APPL????' > "$B/Contents/PkgInfo"

printf 'Building Darumaz %s (native Blood window + CLI)\n' "$VERSION"
(cd "$ROOT/blood" && blood build darumaz.gui.main -o "$B/Contents/MacOS/darumaz") >/dev/null
(cd "$ROOT/blood" && blood build darumaz.main -o "$STAGE/darumaz-cli") >/dev/null
cp "$ICON_SRC" "$B/Contents/Resources/Darumaz.icns"

# Bundle edo-host when it is available so Render WAV and Play use the full
# engine (Plaits voices, vector shapes, samples, clips and hosted plugins).
HOST_SRC=""
for cand in "$ROOT/assets/edo-host-macos-$(uname -m)" "$ROOT/edo-host" "/Applications/Daruma.app/Contents/MacOS/edo-host" "/usr/local/bin/edo-host"; do
  if [ -f "$cand" ]; then HOST_SRC="$cand"; break; fi
done
if [ -n "$HOST_SRC" ]; then
  cp "$HOST_SRC" "$B/Contents/MacOS/edo-host"
  chmod 755 "$B/Contents/MacOS/edo-host"
else
  printf 'install.sh: edo-host not found; full-engine renders will fall back to the reduced Blood renderer\n'
fi

cat > "$B/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleDevelopmentRegion</key>
  <string>English</string>
  <key>CFBundleDisplayName</key>
  <string>Darumaz</string>
  <key>CFBundleName</key>
  <string>Darumaz</string>
  <key>CFBundleIdentifier</key>
  <string>com.roseaudio.darumaz</string>
  <key>CFBundleExecutable</key>
  <string>darumaz</string>
  <key>CFBundleIconFile</key>
  <string>Darumaz.icns</string>
  <key>CFBundlePackageType</key>
  <string>APPL</string>
  <key>CFBundleInfoDictionaryVersion</key>
  <string>6.0</string>
  <key>CFBundleShortVersionString</key>
  <string>${VERSION}</string>
  <key>CFBundleVersion</key>
  <string>${VERSION}</string>
  <key>LSMinimumSystemVersion</key>
  <string>11.0</string>
  <key>LSApplicationCategoryType</key>
  <string>public.app-category.music</string>
  <key>NSHighResolutionCapable</key>
  <true/>
</dict>
</plist>
PLIST
plutil -lint "$B/Contents/Info.plist" >/dev/null

codesign --force --deep --sign - "$B" >/dev/null
codesign --verify --deep --strict "$B"

mkdir -p "$DEST"
rm -rf "$APP"
ditto "$B" "$APP"

# Remove the old name of this app when installing into /Applications.
if [ "$DEST" = "/Applications" ]; then
  rm -rf "/Applications/Daruma in Blood.app"
fi

mkdir -p "$CLI_DEST"
install -m 755 "$STAGE/darumaz-cli" "$CLI_DEST/darumaz"
if [ "$DEST" = "/Applications" ]; then
  rm -f "$CLI_DEST/daruma-blood"
fi

echo "Installed $APP ($VERSION)"
echo "Installed $CLI_DEST/darumaz ($VERSION)"
