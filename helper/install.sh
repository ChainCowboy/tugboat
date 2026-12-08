#!/bin/bash
# Builds Tugboat Helper on this Mac and installs it in ~/Applications.
# Building it yourself means macOS shows no "unidentified developer" warning.
set -euo pipefail
cd "$(dirname "$0")"

if ! xcode-select -p >/dev/null 2>&1; then
  echo "Tugboat Helper needs Apple's free command line tools. A window will open to install them."
  echo "When that finishes, run this script again."
  xcode-select --install || true
  exit 1
fi
if [ ! -f "$HOME/.tugboat/config.json" ]; then
  echo "Run the Tugboat setup command from the Build page first (it saves your key), then run this again."
  exit 1
fi

echo "Building… (the first build takes a minute or two)"
swift build -c release

APP="$HOME/Applications/Tugboat Helper.app"
pkill -x TugboatHelper 2>/dev/null || true
mkdir -p "$HOME/Applications"
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS"
cp .build/release/TugboatHelper "$APP/Contents/MacOS/TugboatHelper"
cp Info.plist "$APP/Contents/Info.plist"
codesign --force --sign - "$APP"
open "$APP"

echo
echo "Installed: $APP"
echo "Look for the ferry icon in your menu bar."
echo "macOS will ask for Accessibility permission: System Settings > Privacy & Security > Accessibility > turn on Tugboat Helper."
echo "After rebuilding, macOS may ask again: turn it off and on in that list."
