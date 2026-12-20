#!/bin/sh
# Local Certificate Authority for LAN devices.
#
# Runs in s6's cont-init sequence, before NPM's services start.
# When the `local_ca` option is enabled it:
#   1. creates a private root CA once (kept across restarts and updates),
#   2. issues / renews a server certificate for the configured names and IPs,
#   3. optionally copies that certificate over an NPM "Custom" certificate so
#      renewals are picked up automatically.
#
# Everything is written to /ssl/local-ca (reachable from the Samba / SSH apps).

OPTIONS=/data/options.json
CA_DIR=/ssl/local-ca
RENEW_DAYS=30

log() { echo "[local-ca] $*"; }

set -f   # no globbing: domains like *.casa.lan must stay literal

[ -f "$OPTIONS" ] || exit 0

if ! command -v openssl >/dev/null 2>&1; then
  log "openssl not found in image, skipping"
  exit 0
fi

# Read an option with node (always present in the NPM image).
opt() {
  node -e '
    const o = JSON.parse(require("fs").readFileSync(process.argv[1], "utf8"));
    const v = o[process.argv[2]];
    if (Array.isArray(v)) console.log(v.join("\n"));
    else if (v !== undefined && v !== null) console.log(String(v));
  ' "$OPTIONS" "$1"
}

[ "$(opt local_ca)" = "true" ] || exit 0

CA_NAME=$(opt local_ca_name)
[ -n "$CA_NAME" ] || CA_NAME="Home Assistant Local CA"
DOMAINS=$(opt local_ca_domains)
IPS=$(opt local_ca_ips)
DAYS=$(opt local_ca_cert_days)
[ -n "$DAYS" ] || DAYS=825
CONSTRAINT=$(opt local_ca_constraint_domain)
NPM_CERT_ID=$(opt local_ca_npm_cert_id)

if [ -z "$DOMAINS" ] && [ -z "$IPS" ]; then
  log "local_ca enabled but no domains or IPs configured, nothing to issue"
fi

mkdir -p "$CA_DIR"
chmod 700 "$CA_DIR"
umask 077

# --- 1. Root CA (created only once) -----------------------------------------
if [ ! -f "$CA_DIR/ca.key" ] || [ ! -f "$CA_DIR/ca.crt" ]; then
  log "creating root CA \"$CA_NAME\""
  {
    echo "[req]"
    echo "distinguished_name = dn"
    echo "prompt = no"
    echo "[dn]"
    echo "CN = $CA_NAME"
    echo "[v3_ca]"
    echo "basicConstraints = critical, CA:TRUE, pathlen:0"
    echo "keyUsage = critical, keyCertSign, cRLSign"
    echo "subjectKeyIdentifier = hash"
    if [ -n "$CONSTRAINT" ]; then
      # Limit what this CA can ever sign: one DNS suffix + private IPv4 ranges.
      echo "nameConstraints = critical, permitted;DNS:$CONSTRAINT, permitted;IP:10.0.0.0/255.0.0.0, permitted;IP:172.16.0.0/255.240.0.0, permitted;IP:192.168.0.0/255.255.0.0"
    fi
  } > "$CA_DIR/ca.cnf"

  openssl ecparam -name prime256v1 -genkey -noout -out "$CA_DIR/ca.key" &&
  openssl req -x509 -new -key "$CA_DIR/ca.key" -sha256 -days 3650 \
    -config "$CA_DIR/ca.cnf" -extensions v3_ca -out "$CA_DIR/ca.crt" || {
      log "ERROR creating CA"; rm -f "$CA_DIR/ca.key" "$CA_DIR/ca.crt"; exit 0; }
  rm -f "$CA_DIR/server.crt"   # force a new leaf signed by the new CA
fi

# Public copies for installing on phones / PCs.
chmod 644 "$CA_DIR/ca.crt"
openssl x509 -in "$CA_DIR/ca.crt" -outform DER -out "$CA_DIR/ca.cer"
chmod 644 "$CA_DIR/ca.cer"

[ -n "$DOMAINS$IPS" ] || exit 0

# --- 2. Server certificate --------------------------------------------------
SAN=""
for d in $DOMAINS; do SAN="${SAN:+$SAN, }DNS:$d"; done
for i in $IPS;     do SAN="${SAN:+$SAN, }IP:$i";  done
CN=$(printf '%s\n' $DOMAINS $IPS | head -n 1)
CA_FP=$(openssl x509 -noout -fingerprint -sha256 -in "$CA_DIR/ca.crt" | cut -d= -f2)
WANT="$SAN|$DAYS|$CA_FP"

need_new=0
if [ ! -f "$CA_DIR/server.crt" ] || [ ! -f "$CA_DIR/server.key" ]; then
  need_new=1; reason="missing"
elif [ "$(cat "$CA_DIR/server.san" 2>/dev/null)" != "$WANT" ]; then
  need_new=1; reason="settings or CA changed"
elif ! openssl x509 -checkend $((RENEW_DAYS * 86400)) -noout -in "$CA_DIR/server.crt" >/dev/null; then
  need_new=1; reason="expires in less than $RENEW_DAYS days"
fi

if [ "$need_new" = 1 ]; then
  log "issuing server certificate ($reason): $SAN"
  {
    echo "[req]"
    echo "distinguished_name = dn"
    echo "prompt = no"
    echo "[dn]"
    echo "CN = $CN"
    echo "[v3_srv]"
    echo "basicConstraints = critical, CA:FALSE"
    echo "keyUsage = critical, digitalSignature"
    echo "extendedKeyUsage = serverAuth"
    echo "subjectKeyIdentifier = hash"
    echo "authorityKeyIdentifier = keyid"
    echo "subjectAltName = $SAN"
  } > "$CA_DIR/server.cnf"

  openssl ecparam -name prime256v1 -genkey -noout -out "$CA_DIR/server.key.new" &&
  openssl req -new -key "$CA_DIR/server.key.new" -config "$CA_DIR/server.cnf" \
    -out "$CA_DIR/server.csr" &&
  openssl x509 -req -in "$CA_DIR/server.csr" -CA "$CA_DIR/ca.crt" -CAkey "$CA_DIR/ca.key" \
    -CAcreateserial -sha256 -days "$DAYS" -extfile "$CA_DIR/server.cnf" \
    -extensions v3_srv -out "$CA_DIR/server.crt.new" || {
      log "ERROR issuing server certificate"
      rm -f "$CA_DIR/server.key.new" "$CA_DIR/server.crt.new"; exit 0; }

  mv "$CA_DIR/server.key.new" "$CA_DIR/server.key"
  mv "$CA_DIR/server.crt.new" "$CA_DIR/server.crt"
  rm -f "$CA_DIR/server.csr"
  echo "$WANT" > "$CA_DIR/server.san"
  if ! openssl verify -CAfile "$CA_DIR/ca.crt" "$CA_DIR/server.crt" >/dev/null 2>&1; then
    log "WARNING: some names are outside local_ca_constraint_domain ($CONSTRAINT); devices will reject this certificate"
  fi
else
  log "server certificate still valid"
fi
chmod 644 "$CA_DIR/server.crt"
log "valid until $(openssl x509 -enddate -noout -in "$CA_DIR/server.crt" | cut -d= -f2)"

# --- 3. Keep an NPM "Custom" certificate in sync ----------------------------
case "$NPM_CERT_ID" in
  ''|0) ;;
  *[!0-9]*) log "local_ca_npm_cert_id must be a number" ;;
  *)
    dest="/data/custom_ssl/npm-$NPM_CERT_ID"
    if [ -d "$dest" ]; then
      cp "$CA_DIR/server.crt" "$dest/fullchain.pem"
      cp "$CA_DIR/server.key" "$dest/privkey.pem"
      log "updated NPM custom certificate #$NPM_CERT_ID"
    else
      log "NPM custom certificate #$NPM_CERT_ID not found ($dest); upload it once from the NPM UI"
    fi
    ;;
esac

exit 0
