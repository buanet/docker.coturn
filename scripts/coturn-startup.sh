#!/bin/sh
set -eu
umask 077

fail() {
    echo "Coturn startup error: $1" >&2
    exit 1
}

port=${TURN_PORT:-3478}
username=${TURN_USERNAME:-stunturn}
external=${EXTERNAL_IP_ADDRESS:-}
listening=${LISTENING_IP_ADDRESS:-}

case "$port" in
    *[!0-9]*) fail "TURN_PORT must be a number" ;;
esac
[ "$port" -ge 1 ] && [ "$port" -le 65535 ] || fail "TURN_PORT must be 1..65535"
case "$username" in
    *:*|*[[:cntrl:]]*) fail "Invalid TURN_USERNAME" ;;
esac

if [ -z "$external" ]; then
    external=$(detect-external-ip) || fail "Set EXTERNAL_IP_ADDRESS manually"
fi
case "$external" in
    ''|*[!0-9a-fA-F:./]*) fail "Check EXTERNAL_IP_ADDRESS" ;;
esac
case "$listening" in
    *[!0-9a-fA-F:.]*) fail "Check LISTENING_IP_ADDRESS" ;;
esac

state=/var/lib/coturn
if [ -z "${TURN_PASSWORD:-}" ]; then
    if [ ! -s "$state/generated-password" ]; then
        od -An -N24 -tx1 /dev/urandom | tr -d ' \n' > "$state/generated-password"
    fi
    TURN_PASSWORD=$(cat "$state/generated-password")
    [ "${#TURN_PASSWORD}" -eq 48 ] || fail "Invalid generated password file"
    echo "Read the generated TURN password from $state/generated-password inside the container."
fi
case "$TURN_PASSWORD" in
    *[[:cntrl:]]*|*[[:space:]]) fail "TURN_PASSWORD contains control characters or trailing whitespace" ;;
esac

# Keep credentials out of process arguments and reject extra configuration lines.
config=/tmp/buanet-turnserver.conf
printf 'user=%s:%s\n' "$username" "$TURN_PASSWORD" > "$config"
unset TURN_PASSWORD

set -- -c "$config" --realm=defaultrealm --lt-cred-mech --no-tls \
    --pidfile=/tmp/turnserver.pid --log-file=stdout \
    --listening-port="$port" --external-ip="$external" \
    --no-multicast-peers \
    --denied-peer-ip=10.0.0.0-10.255.255.255 \
    --denied-peer-ip=100.64.0.0-100.127.255.255 \
    --denied-peer-ip=169.254.0.0-169.254.255.255 \
    --denied-peer-ip=172.16.0.0-172.31.255.255 \
    --denied-peer-ip=192.168.0.0-192.168.255.255 \
    --denied-peer-ip=fc00::-fdff:ffff:ffff:ffff:ffff:ffff:ffff:ffff \
    --denied-peer-ip=fe80::-febf:ffff:ffff:ffff:ffff:ffff:ffff:ffff
[ -z "$listening" ] || set -- "$@" --listening-ip="$listening"
[ "${DEBUG:-false}" != true ] || set -- "$@" -V

printf "buanet/coturn %s\n" "${IMAGE_VERSION:-local}"
host=${external%%/*}
case "$host" in *:*) host="[$host]" ;; esac
printf 'Starting Coturn\nSTUN server: stun:%s:%s\nTURN server: turn:%s:%s\nTURN username: %s\n' \
    "$host" "$port" "$host" "$port" "$username"
exec turnserver "$@"
