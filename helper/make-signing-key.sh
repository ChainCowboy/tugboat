#!/bin/bash
# Makes the one permanent signing key for Tugboat Helper and copies it to your clipboard, ready to paste into
# GitHub as the secret HELPER_SIGNING_P12. Every build signed with it keeps your Accessibility permission.
# Nothing is saved on this Mac; the only copy ends up in GitHub's encrypted secrets.
set -euo pipefail
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
cat > "$tmp/cert.cfg" <<CFG
[req]
distinguished_name = dn
x509_extensions = ext
prompt = no
[dn]
CN = Tugboat Helper Signing
O = Tugboat
[ext]
basicConstraints = critical, CA:false
keyUsage = critical, digitalSignature
extendedKeyUsage = critical, codeSigning
CFG
echo "Using: $(/usr/bin/openssl version)"
/usr/bin/openssl req -x509 -newkey rsa:2048 -nodes -days 7300 -config "$tmp/cert.cfg" \
  -keyout "$tmp/key.pem" -out "$tmp/cert.pem" </dev/null
/usr/bin/openssl pkcs12 -export -inkey "$tmp/key.pem" -in "$tmp/cert.pem" -name "Tugboat Helper Signing" \
  -out "$tmp/id.p12" -passout pass:tugboat </dev/null
size=$(wc -c < "$tmp/id.p12" | tr -d ' ')
if [ "$size" -lt 1000 ]; then
  echo "Something went wrong: the key file is only $size bytes. Send Claude this whole window." >&2
  exit 1
fi
/usr/bin/openssl base64 -A -in "$tmp/id.p12" > "$tmp/id.b64"
pbcopy < "$tmp/id.b64"
copied=$(pbpaste | wc -c | tr -d ' ')
echo "Done: $copied characters are on your clipboard (should be about 3,500)."
echo "Paste them into GitHub as HELPER_SIGNING_P12 now, before copying anything else."
