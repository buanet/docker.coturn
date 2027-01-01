# ⚠️ This image has moved to GitHub Container Registry

**Docker Hub builds of `buanet/coturn` are discontinued. Tags on Docker Hub, including `latest` and `stable`, will receive no further updates or security fixes.**

New image location: **`ghcr.io/buanet/coturn`** (Linux amd64 only).

## How to migrate

1. Read the [migration guide](https://github.com/buanet/docker.coturn#moving-from-docker-hub) and [release notes](https://github.com/buanet/docker.coturn/releases).
2. In your Compose file, replace the old image reference with `ghcr.io/buanet/coturn:<version>`. Replace `<version>` with a published version tag. The old `stable` tag has been retired.
3. Pull and recreate the service during a maintenance window. Verify a call from an external network using TURN.

[Setup, examples and environment variables](https://github.com/buanet/docker.coturn#readme)
