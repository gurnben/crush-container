#!/bin/sh
# Crush Container Entrypoint
#
# Modes:
#   INIT_MODE=1  Copy crush binary to /tools and exit (init container mode).
#   Otherwise    Execute the provided command (standalone mode).

set -e

if [ "${INIT_MODE}" = "1" ]; then
    TOOLS_DIR="${TOOLS_DIR:-/tools}"
    CRUSH_BIN="${CRUSH_BIN:-crush}"
    TARGET="${TOOLS_DIR}/${CRUSH_BIN}"

    echo "[crush-init] Copying Crush binary to ${TARGET}..."
    mkdir -p "${TOOLS_DIR}"
    cp /usr/local/bin/crush "${TARGET}"
    chmod +x "${TARGET}"
    echo "[crush-init] Done."
    "${TARGET}" --version 2>/dev/null || true
    exit 0
fi

exec "$@"
