#!/usr/bin/env bash
set -euo pipefail
umask 077
dest=${1:?Indica un directorio nuevo para la clave y el certificado}
mkdir "$dest"
cat >"$dest/tls.cnf" <<'CONF'
[req]
prompt = no
distinguished_name = subject
x509_extensions = extensions
[subject]
CN = demo.lab.test
[extensions]
subjectAltName = DNS:demo.lab.test
basicConstraints = critical,CA:FALSE
extendedKeyUsage = serverAuth
keyUsage = critical,digitalSignature,keyEncipherment
CONF
openssl req -x509 -newkey rsa:2048 -nodes -days 2 -sha256 \
  -config "$dest/tls.cnf" -keyout "$dest/tls.key" -out "$dest/tls.crt"
openssl x509 -in "$dest/tls.crt" -noout -dates -fingerprint -sha256
