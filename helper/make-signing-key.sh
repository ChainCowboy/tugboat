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
/usr/bin/openssl req -x509 -newkey rsa:2048 -nodes -days 7300 -config "$tmp/cert.cfg" \
  -keyout "$tmp/key.pem" -out "$tmp/cert.pem" >/dev/null 2>&1
/usr/bin/openssl pkcs12 -export -inkey "$tmp/key.pem" -in "$tmp/cert.pem" -name "Tugboat Helper Signing" \
  -out "$tmp/id.p12" -passout pass:tugboat >/dev/null 2>&1
base64 -i "$tmp/id.p12" | tr -d '\n' | pbcopy
echo "Done: the signing key is on your clipboard. Paste it into GitHub as HELPER_SIGNING_P12 now (it's gone once you copy something else)."
