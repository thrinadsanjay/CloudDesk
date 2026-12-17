#!/bin/sh
# Container start: seed the logos volume with the built-in logos, create a self-signed TLS
# certificate when none is mounted, then start the gateway.
set -eu

LOGOS_DIR="${LOGOS_DIR:-/app/logos}"
TLS_CERT="${TLS_CERT:-/certs/cert.pem}"
TLS_KEY="${TLS_KEY:-/certs/key.pem}"

if [ -d /app/logos-default ] && [ -w "$LOGOS_DIR" ]; then
  # add missing built-in logos; never overwrite files an administrator uploaded
  cp -Rn /app/logos-default/. "$LOGOS_DIR"/ 2>/dev/null || true
fi

if [ "${TLS_AUTOGEN:-true}" = "true" ] && { [ ! -s "$TLS_CERT" ] || [ ! -s "$TLS_KEY" ]; }; then
  certs_dir="$(dirname "$TLS_CERT")"
  if [ -w "$certs_dir" ]; then
    name="${DISPLAY_HOSTNAME:-localhost}"
    openssl req -x509 -newkey rsa:2048 -sha256 -days 825 -nodes \
      -keyout "$TLS_KEY" -out "$TLS_CERT" -subj "/CN=${name}" \
      -addext "subjectAltName=DNS:localhost,DNS:${name},IP:127.0.0.1" >/dev/null 2>&1
    chmod 600 "$TLS_KEY"
    echo "Generated a self-signed TLS certificate for ${name} (replace ${TLS_CERT} and ${TLS_KEY} to use your own)"
  else
    echo "No TLS certificate at ${TLS_CERT} and ${certs_dir} is read-only: HTTPS stays off"
  fi
fi

exec "$@"
