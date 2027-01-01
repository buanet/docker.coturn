FROM ghcr.io/coturn/coturn:4.19.2-r0
ARG IMAGE_VERSION=local
ENV IMAGE_VERSION=$IMAGE_VERSION
LABEL org.opencontainers.image.source="https://github.com/buanet/docker.coturn" \
      org.opencontainers.image.description="STUN and TURN for WebRTC phone systems with one account configured through environment variables" \
      org.opencontainers.image.version="$IMAGE_VERSION"

COPY LICENSE.md /usr/share/licenses/buanet-coturn/LICENSE.md
COPY --chmod=755 scripts/coturn-startup.sh /usr/local/bin/coturn-startup
USER nobody:nogroup
ENTRYPOINT ["/usr/local/bin/coturn-startup"]
