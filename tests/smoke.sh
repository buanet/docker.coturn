#!/bin/sh
set -eu
image=${1:-coturn-test}
network=coturn-test-$$
cleanup() {
    if [ -n "${id:-}" ]; then docker rm -f "$id" >/dev/null; fi
    docker network rm "$network" >/dev/null
}
docker network create --internal --subnet=192.0.2.0/28 "$network" >/dev/null
trap cleanup EXIT
ip=192.0.2.2
id=$(docker run -d --network "$network" --ip "$ip" -e EXTERNAL_IP_ADDRESS="$ip" \
    -e LISTENING_IP_ADDRESS="$ip" -e TURN_PORT=3479 \
    -e TURN_USERNAME=phone -e TURN_PASSWORD='test-only!42' -e DEBUG=true "$image")
sleep 2
docker exec "$id" cat /usr/share/licenses/buanet-coturn/LICENSE.md | cmp - LICENSE.md
docker exec "$id" test -s /usr/share/licenses/coturn/LICENSE
docker exec "$id" turnutils_stunclient -p 3479 "$ip"
if docker exec "$id" turnutils_uclient -y -n 1 -u phone -w wrong -p 3479 "$ip"; then
    echo "Unexpected success with invalid credentials" >&2
    exit 1
fi
docker exec "$id" turnutils_uclient -y -n 3 -u phone -w 'test-only!42' -p 3479 "$ip"
if docker logs "$id" 2>&1 | grep -q 'test-only'; then exit 1; fi
docker rm -f "$id" >/dev/null
id=$(docker run -d --network none -e LISTENING_IP_ADDRESS=127.0.0.1 -e EXTERNAL_IP_ADDRESS=127.0.0.1 "$image")
sleep 1
password=$(docker exec "$id" cat /var/lib/coturn/generated-password)
[ "${#password}" -eq 48 ]
docker restart "$id" >/dev/null
sleep 1
[ "$password" = "$(docker exec "$id" cat /var/lib/coturn/generated-password)" ]
if docker logs "$id" 2>&1 | grep -q "$password"; then exit 1; fi
