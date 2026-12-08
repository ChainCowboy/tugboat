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

# A private signing identity, made once on this Mac. macOS ties the Accessibility permission to how an app
# is signed; with the same identity every time, the permission survives rebuilds.
IDENTITY="Tugboat Helper (this Mac)"
KEYCHAIN="$HOME/Library/Keychains/login.keychain-db"
make_identity() {
  security find-certificate -c "$IDENTITY" "$KEYCHAIN" >/dev/null 2>&1 && return 0
  echo "Creating a private signing identity for Tugboat Helper (once)…"
  local tmp; tmp="$(mktemp -d)"
  cat > "$tmp/cert.cfg" <<CFG
[req]
distinguished_name = dn
x509_extensions = ext
prompt = no
[dn]
CN = $IDENTITY
[ext]
basicConstraints = critical, CA:false
keyUsage = critical, digitalSignature
extendedKeyUsage = critical, codeSigning
CFG
  # macOS's own openssl (LibreSSL) writes a .p12 the keychain can import.
  /usr/bin/openssl req -x509 -newkey rsa:2048 -nodes -days 3650 -config "$tmp/cert.cfg" \
      -keyout "$tmp/key.pem" -out "$tmp/cert.pem" >/dev/null 2>&1 &&
    /usr/bin/openssl pkcs12 -export -inkey "$tmp/key.pem" -in "$tmp/cert.pem" -name "$IDENTITY" \
      -out "$tmp/id.p12" -passout pass:tugboat >/dev/null 2>&1 &&
    security import "$tmp/id.p12" -k "$KEYCHAIN" -P tugboat -T /usr/bin/codesign >/dev/null 2>&1
  local ok=$?
  rm -rf "$tmp"
  return $ok
}
sign_app() {
  if make_identity && codesign --force --sign "$IDENTITY" "$APP" 2>/dev/null; then
    echo "Signed with your private identity: Accessibility permission will stick across updates."
  else
    codesign --force --sign - "$APP"
    echo "Signed without an identity: after each rebuild, re-allow Tugboat Helper under Accessibility."
  fi
}

echo "Building… (the first build takes a minute or two)"
swift build -c release

APP="$HOME/Applications/Tugboat Helper.app"
pkill -x TugboatHelper 2>/dev/null || true
mkdir -p "$HOME/Applications"
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS"
cp .build/release/TugboatHelper "$APP/Contents/MacOS/TugboatHelper"
cp Info.plist "$APP/Contents/Info.plist"
sign_app
open "$APP"

echo
echo "Installed: $APP"
echo "Look for the ferry icon in your menu bar."
echo "macOS will ask for Accessibility permission: System Settings > Privacy & Security > Accessibility > turn on Tugboat Helper."
echo "If it doesn't pick up your typing, remove Tugboat Helper from that list with –, then add it back with +."

