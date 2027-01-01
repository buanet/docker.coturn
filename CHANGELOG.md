# Changelog

## Unreleased

- Include the project license and Coturn attribution in the image at `/usr/share/licenses/buanet-coturn/LICENSE.md`.

## [4.19.2-r0-b2](https://github.com/buanet/docker.coturn/releases/tag/4.19.2-r0-b2) (2027-01-01)

### Before upgrading

- Switch to `ghcr.io/buanet/coturn:4.19.2-r0-b2`. Docker Hub and the `stable` tag no longer receive updates. Pin a full version in production.
- New images support Linux amd64 only. ARMv7 and ARM64 builds have been discontinued.
- Rotate passwords printed by previous versions. The Compose example now requires a fixed `TURN_PASSWORD`.
- Check that media endpoints are reachable via public addresses. Private and multicast relay destinations are blocked. See the [migration guide](README.md#upgrading-from-10).

### Changes

- Update the Coturn base image from `4.6.3-r3` to `4.19.2-r0`.
- Keep passwords out of startup logs and command arguments. Reuse generated passwords when the same container restarts.
- Show the image version and STUN/TURN addresses in Docker logs.
- Correct the spelling of `EXTERNAL_IP_ADDRESS` in the Compose example.
- Run STUN and authenticated TURN tests before publishing versioned images and `latest` to GHCR.

## [v1.0.0](https://github.com/buanet/docker.coturn/releases/tag/v1.0.0) (2025-04-02)

- Pin the Coturn base image to `4.6.3-r3`.
- Add documentation, test the release workflows and revise the use of the `latest` tag.

## v0.1.0 (2025-03-05)

- First functional test build.

## [v0.0.1](https://github.com/buanet/docker.coturn/releases/tag/v0.0.1) (2025-03-03)

- Initial release.
