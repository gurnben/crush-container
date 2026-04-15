# Crush Agent Container
#
# Standalone container image with the Crush CLI for use as a Kubernetes
# session pod in agent orchestrators (agent-swarm/swarmer, etc.).
#
# Modes:
#   Standalone (default):  crush is on PATH; run any crush command directly.
#   Init container:        Set INIT_MODE=1 to copy the binary to /tools/crush.
#
# Usage:
#   # Standalone — as a session pod:
#   containers:
#     - name: crush
#       image: ghcr.io/gurnben/crush-container:latest
#       command: ["crush", "run", "--yolo", "implement the feature"]
#
#   # Init container — inject binary into a shared volume:
#   initContainers:
#     - name: crush-init
#       image: ghcr.io/gurnben/crush-container:latest
#       env:
#         - name: INIT_MODE
#           value: "1"
#       volumeMounts:
#         - name: tools
#           mountPath: /tools
#
# Build:
#   docker build --build-arg CRUSH_VERSION=0.57.0 -t crush:latest .

FROM debian:bookworm-slim

ARG CRUSH_VERSION
LABEL org.opencontainers.image.title="crush-container" \
      org.opencontainers.image.description="Crush CLI agent container" \
      org.opencontainers.image.source="https://github.com/gurnben/crush-container" \
      org.opencontainers.image.version="${CRUSH_VERSION}"

RUN apt-get update && apt-get install -y --no-install-recommends \
        ca-certificates \
        curl \
        git \
        openssh-client \
    && rm -rf /var/lib/apt/lists/*

ARG TARGETARCH
RUN set -ex; \
    case "${TARGETARCH}" in \
        amd64)  ARCH="x86_64" ;; \
        arm64)  ARCH="arm64" ;; \
        *)      echo "Unsupported architecture: ${TARGETARCH}" && exit 1 ;; \
    esac; \
    FILENAME="crush_${CRUSH_VERSION}_Linux_${ARCH}.tar.gz"; \
    URL="https://github.com/charmbracelet/crush/releases/download/v${CRUSH_VERSION}/${FILENAME}"; \
    echo "Downloading Crush v${CRUSH_VERSION} for ${ARCH}..."; \
    curl --retry 5 --retry-delay 3 --retry-all-errors -fsSL "${URL}" \
        | tar -xz -C /usr/local/bin crush; \
    chmod +x /usr/local/bin/crush; \
    crush --version

RUN apt-get purge -y curl && apt-get autoremove -y && rm -rf /var/lib/apt/lists/*

RUN mkdir -p /root/.config/crush /root/.local/share/crush

COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

WORKDIR /workspace

ENV CRUSH_DISABLE_METRICS=1 \
    DO_NOT_TRACK=1

ENTRYPOINT ["/entrypoint.sh"]
CMD ["sleep", "infinity"]
