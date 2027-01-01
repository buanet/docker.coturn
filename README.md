# Simple Coturn (STUN/TURN) Docker Implementation

[![Release](https://img.shields.io/github/v/release/buanet/docker.coturn?style=flat)](https://github.com/buanet/docker.coturn/releases)
[![GHCR](https://img.shields.io/badge/GHCR-buanet%2Fcoturn-blue)](https://github.com/buanet/docker.coturn/pkgs/container/coturn)
[![Arch](https://img.shields.io/badge/Linux-amd64-blue)](https://github.com/buanet/docker.coturn/releases)<br>
[![Static Badge](https://img.shields.io/badge/license-MIT-green)](https://github.com/buanet/docker.coturn/blob/main/LICENSE.md)
[![Donate](https://img.shields.io/badge/donate-paypal-blue?style=flat)](https://paypal.me/buanet)

## :question: Why this image?

This image helps people new to Coturn run a STUN/TURN server for WebRTC calls. The goal is to make a common setup with one TURN account easy to deploy in Docker without having to write a Coturn configuration file.

It builds on the [official Coturn image](https://github.com/coturn/coturn/tree/master/docker/coturn). Set the account credentials through environment variables. At startup, the container detects the public IP address unless you specify one and prints the STUN and TURN addresses you can enter in your phone system.

The container runs as `nobody` and logs to Docker. It uses long-term credentials with the realm `defaultrealm`. STUN and TURN are available over UDP and TCP. TLS and DTLS are disabled.

## :label: Choosing a version

For production, pin a full version from the [release notes](https://github.com/buanet/docker.coturn/releases). For example, `4.19.2-r0-b1` identifies Coturn image `4.19.2-r0` with wrapper revision `b1`. The Compose file includes an example pin.

New images are published only at **`ghcr.io/buanet/coturn`** for Linux on x86-64 (amd64). Use `latest` for testing. The Docker Hub repository and the `stable` tag no longer receive updates.

## :rocket: Installation

1. Use a host with a public IP or port-preserving 1:1 NAT. Host networking shares the server's interfaces. Check for port conflicts.
2. Allow inbound **3478/UDP and 3478/TCP** for clients and **49152–65535/UDP** for relayed media. Forward these same ports behind NAT. Restrict network access where possible.
3. Select a published version from the [release notes](https://github.com/buanet/docker.coturn/releases) and replace the example tag below. Use the [full Compose file](docker-compose.yml) or save this minimal example as `compose.yaml` in a new directory.

```yaml
services:
  coturn:
    image: ghcr.io/buanet/coturn:4.19.2-r0-b1
    restart: unless-stopped
    network_mode: host
    environment:
      TURN_USERNAME: ${TURN_USERNAME:-stunturn}
      TURN_PASSWORD: ${TURN_PASSWORD:?Set TURN_PASSWORD in .env}
      EXTERNAL_IP_ADDRESS: ${EXTERNAL_IP_ADDRESS:-}
```

4. Generate a password once and start the service. If you already have a protected `.env` file, add `TURN_PASSWORD` there and skip the first command.

```sh
(umask 077 && set -C && printf 'TURN_PASSWORD=%s\n' "$(openssl rand -hex 24)" > .env)
docker compose up -d
docker compose logs coturn
```

5. Enter the STUN and TURN addresses shown at startup in your phone system. For example, use `stun:turn.example.org:3478` and `turn:turn.example.org:3478` if that name resolves to your public address. Set the TURN username to `stunturn` and copy the password from `.env`. Verify media in both directions from an external network with TURN forced. A successful STUN lookup alone does not test the relay.

## :gear: Environment variables

| Environment variable | Default | Purpose |
| --- | --- | --- |
| `LISTENING_IP_ADDRESS` | All interfaces | Local IP to bind on a multi-interface host |
| `EXTERNAL_IP_ADDRESS` | Automatic IPv4 detection | Advertised address. Set this explicitly if detection fails or NAT uses another address. For a mapping use `public-ip/private-ip`. |
| `TURN_PORT` | 3478 | Client port for TCP and UDP. Update the firewall and clients together. |
| `TURN_USERNAME` | stunturn | TURN account name without a colon or control characters |
| `TURN_PASSWORD` | Generated | Use a long random password without control characters or trailing whitespace. The Compose example requires a fixed password. |
| `DEBUG` | false | Set to `true` for verbose troubleshooting logs. |

Docker administrators can inspect environment variables. Protect the env file and Docker access. When running without a password, read the generated value with `docker exec CONTAINER cat /var/lib/coturn/generated-password`. It survives a restart. Recreating the container can change it. Use a fixed password for production.

The [full Compose file](docker-compose.yml) forwards all six settings. For example, on a host behind 1:1 NAT you can add these lines to `.env` alongside your password. Replace the example addresses with your local and public IPs.

```dotenv
TURN_USERNAME=phone
LISTENING_IP_ADDRESS=192.168.1.20
EXTERNAL_IP_ADDRESS=203.0.113.20
```

## :arrow_up: Updates and migration

### Moving from Docker Hub

In your existing Compose service, replace `buanet/coturn` with `ghcr.io/buanet/coturn` and select a published version from the [release notes](https://github.com/buanet/docker.coturn/releases). Keep the service name and review the settings below. Allow access to GHCR if your network restricts registry downloads.

### Upgrading from 1.0

- ARM hosts no longer receive compatible builds. Before updating, migrate to an amd64 host or configure the upstream Coturn image for ARM.
- Rotate credentials that appeared in previous container logs. Update the phone system at the same time.
- Check the spelling of `EXTERNAL_IP_ADDRESS`. The old Compose sample had an extra D.
- Relay traffic to private IPv4 networks, carrier-grade NAT addresses, link-local addresses, IPv6 unique local addresses and multicast destinations is blocked. Check that media endpoints use reachable public addresses before upgrading. Private clients can still authenticate. Use firewall rules to protect other local services and the host's public IPs.
- If migrating the old Compose service, stop the old container before starting the new one. Both use the same host ports.
- For a rollback, record your previous image digest and keep a copy of the previous configuration.

### Production upgrades

Review the [changelog](CHANGELOG.md) before upgrading. The commands below assume the service is named `coturn`.

1. Subscribe to [GitHub releases](https://github.com/buanet/docker.coturn/releases) and regularly check for security fixes. Pinned installations require manual updates.
2. Read the release notes for all intervening versions, including linked Coturn changes. Record the current image tag or digest and back up your configuration and credentials.
3. Test the chosen version on a separate host. Change the Compose `image` tag and run `docker compose pull coturn` followed by `docker compose up -d coturn` during a maintenance window. Restarting the server interrupts active relay sessions.
4. Check the version in the startup log and verify an external call using TURN. To roll back, restore the previous image reference and configuration, then run `docker compose up -d coturn` again.

## :copyright: License

See [LICENSE.md](LICENSE.md) for the MIT license and Coturn attribution.
