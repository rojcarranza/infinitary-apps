#!/bin/bash
# A code-signing certificate made on, trusted on and discarded with this one disposable Mac.
set -euo pipefail
node scripts/installer-environment.ts
W="$RUNNER_TEMP/rehearsal-certificate"
mkdir -m 700 "$W"
cat > "$W/c.cnf" <<'C'
[req]
distinguished_name=dn
x509_extensions=ext
prompt=no
[dn]
CN=Installer rehearsal
[ext]
basicConstraints=critical,CA:FALSE
keyUsage=critical,digitalSignature
extendedKeyUsage=critical,codeSigning
C
PASSWORD="$(/usr/bin/openssl rand -hex 24)"
echo "::add-mask::$PASSWORD"
export PASSWORD
/usr/bin/openssl req -x509 -nodes -newkey rsa:2048 -days 2 -config "$W/c.cnf" -keyout "$W/key.pem" -out "$W/cert.pem"
/usr/bin/openssl pkcs12 -export -inkey "$W/key.pem" -in "$W/cert.pem" -out "$W/c.p12" -passout env:PASSWORD
sudo /usr/bin/security add-trusted-cert -d -r trustRoot -p codeSign -k /Library/Keychains/System.keychain "$W/cert.pem"
MAC_DEVELOPER_ID_CERT_P12="$(base64 < "$W/c.p12" | tr -d '\n')" MAC_DEVELOPER_ID_CERT_PASSWORD="$PASSWORD" \
  APP_STORE_CONNECT_API_KEY="$(printf unused | base64)" node scripts/installer-signing.mjs restore
rm -rf "$W"
