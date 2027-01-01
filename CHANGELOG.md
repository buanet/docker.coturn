## Changelog

### Unreleased
* Move distribution to `ghcr.io/buanet/coturn`. Update existing Compose image references and select a published version.
* Publish only linux/amd64 images. ARMv7 and ARM64 builds are discontinued.
* Update Coturn to 4.19.2-r0 and use the upstream non-root runtime.
* Keep passwords out of startup logs and command arguments. Reuse generated credentials on restart.
* Restrict private and multicast relay destinations. Review the migration guide before upgrading.
* Refresh Compose, automate tested builds and retire the `stable` channel. Pin a full upstream-based version and review release notes before upgrading.

### v1.0.0
* pinning to coturn:4.6.3-r3
* adding docs
* testing new workflows
* redefine latest tag

### v0.1.0 (05.03.2025)
* Testing release (first functional release)

### v0.0.1 (03.03.2025)
* initial release