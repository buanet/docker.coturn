# Developer notes

The [GitHub Actions workflow](.github/workflows/build-latest-image.yml) runs the following checks on pull requests and pushes to `main`. Run them from the repository root on Linux amd64 with Docker and Docker Compose installed.

## Local verification

```sh
TURN_PASSWORD=test docker compose config --quiet
docker build --platform linux/amd64 -t coturn-test .
timeout 60 sh tests/smoke.sh
```

The test creates a temporary internal Docker network using 192.0.2.0/28. It checks STUN, authenticated TURN traffic, credential logging and generated password reuse on restart. External NAT and firewall behavior require a separate deployment test.

## Publishing prerequisites

- Grant this repository write access to the GHCR package. The workflow uses the built-in GitHub token to publish packages, push tags and create releases.
- Check that [the GHCR package](https://github.com/buanet/docker.coturn/pkgs/container/coturn) is public and linked to this repository. Before announcing a release, verify anonymous access with `docker --config "$(mktemp -d)" manifest inspect ghcr.io/buanet/coturn:TAG` using the published tag.

## Creating a release

Keep `main` ready for publication. The scheduled job checks for new upstream Docker releases daily at 23:42 UTC. It skips an upstream version that already has a published build.

To release wrapper changes, open [Test and publish Coturn](https://github.com/buanet/docker.coturn/actions/workflows/build-latest-image.yml), select **Run workflow** on `main` and enter the changes and upgrade instructions. A manual run also uses the newest upstream release.

1. The workflow selects the next available tag for the upstream base. The first build uses `-b1`. A manual rebuild of the same base increments the revision.
2. It updates the Dockerfile and Compose examples in the checkout, builds the amd64 image and runs the [smoke test](tests/smoke.sh).
3. It records the tested files in a Git tag and pushes the versioned image to GHCR. The release commit leaves `main` unchanged.
4. It checks anonymous manifest access with an empty Docker configuration. Only after that succeeds, it creates a GitHub release with upgrade links and updates `latest` on GHCR.

## Failed publications

Check the [workflow logs](https://github.com/buanet/docker.coturn/actions), GitHub release and GHCR. If a run failed after pushing the Git tag, fix the cause and run the workflow manually to allocate a new revision. Never reuse a reserved tag.
