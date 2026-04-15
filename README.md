# Crush Container

Standalone container image packaging the [Crush](https://github.com/charmbracelet/crush) CLI on **Red Hat UBI 9 Minimal** for use in Kubernetes agent pods.

## Modes

### Standalone (default)

Crush is on `PATH` at `/usr/local/bin/crush`. Use this mode when the container runs directly as a session pod:

```yaml
containers:
  - name: crush
    image: ghcr.io/gurnben/crush-container:latest
    command: ["crush", "run", "--yolo", "implement the feature"]
    env:
      - name: ANTHROPIC_API_KEY
        valueFrom:
          secretKeyRef:
            name: crush-secret
            key: ANTHROPIC_API_KEY
```

The default entrypoint command is `sleep infinity` — suitable for TUI-mode sessions where a user connects via `kubectl exec` or xterm.js.

### Init Container

Set `INIT_MODE=1` to copy the crush binary to a shared volume and exit:

```yaml
initContainers:
  - name: crush-init
    image: ghcr.io/gurnben/crush-container:latest
    env:
      - name: INIT_MODE
        value: "1"
    volumeMounts:
      - name: tools
        mountPath: /tools
containers:
  - name: agent
    image: your-dev-image:latest
    command: ["/tools/crush", "run", "--yolo", "..."]
    volumeMounts:
      - name: tools
        mountPath: /tools
```

## Building

```bash
make build CRUSH_VERSION=0.57.0
make test
make push
```

## Base Image

**Red Hat UBI 9 Minimal** (`registry.access.redhat.com/ubi9/ubi-minimal`) — freely redistributable, FIPS-capable, and compatible with OpenShift and RHEL-based clusters.

## Included Tools

| Tool | Purpose |
|------|----------|
| `crush` | Charmbracelet Crush CLI agent |
| `git` | Version control |
| `ssh` | SSH client for git over SSH |
| `ca-certificates` | TLS root certificates |

## Environment Variables

| Variable | Default | Description |
|----------|---------|-------------|
| `INIT_MODE` | _(unset)_ | Set to `1` for init-container mode |
| `TOOLS_DIR` | `/tools` | Target directory in init mode |
| `CRUSH_BIN` | `crush` | Binary name in init mode |
| `CRUSH_DISABLE_METRICS` | `1` | Disable Crush telemetry |
| `DO_NOT_TRACK` | `1` | Respect Do Not Track convention |

## Architecture Support

Supports `amd64` and `arm64` via Docker's `TARGETARCH` build argument. Crush is built with `CGO_ENABLED=0` — fully static, no glibc dependency.
