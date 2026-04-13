# Crush Container

Init container image that packages the [Crush](https://github.com/charmbracelet/crush) CLI binary for use in Kubernetes pods. Used by KubeOpenCode to inject Crush into task pods via a shared `/tools` volume.

## How It Works

1. The init container starts and runs `entrypoint.sh`
2. The entrypoint copies the Crush binary from `/crush` to `/tools/crush`
3. The work container then executes `/tools/crush run "prompt"`

## Building

```bash
make build CRUSH_VERSION=0.56.0
```

The image is tagged as both `ghcr.io/gurnben/crush-container:0.56.0` and `ghcr.io/gurnben/crush-container:latest`.

To build and push:

```bash
make build-push CRUSH_VERSION=0.56.0
```

## Usage in a KubeOpenCode Agent

Set `agentImage` to this container image in your Agent spec:

```yaml
apiVersion: kubeopencode.io/v1alpha1
kind: Agent
metadata:
  name: crush-agent
spec:
  agentImage: ghcr.io/gurnben/crush-container:0.56.0
  executorImage: ghcr.io/kubeopencode/kubeopencode-agent-devbox:latest
  command:
    - /tools/crush
    - run
    - --yolo
    - "implement the feature described in the issue"
```

The operator will configure the init container and shared volume automatically. At pod startup:

```yaml
initContainers:
  - name: crush-init
    image: ghcr.io/gurnben/crush-container:0.56.0
    volumeMounts:
      - name: tools
        mountPath: /tools
containers:
  - name: agent
    image: ghcr.io/kubeopencode/kubeopencode-agent-devbox:latest
    command: ["/tools/crush", "run", "--yolo", "..."]
    volumeMounts:
      - name: tools
        mountPath: /tools
```

## Environment Variables

| Variable    | Default  | Description                        |
|-------------|----------|------------------------------------|
| `TOOLS_DIR` | `/tools` | Target directory for the binary    |
| `CRUSH_BIN` | `crush`  | Name of the binary in `TOOLS_DIR`  |

## Updating Crush Version

1. Check the latest release at https://github.com/charmbracelet/crush/releases
2. Build with the new version: `make build CRUSH_VERSION=<new-version>`
3. Push: `make push CRUSH_VERSION=<new-version>`
4. Update the Agent spec to reference the new image tag

## Architecture Support

Supports `amd64` and `arm64` via Docker's `TARGETARCH` build argument. Crush is built with `CGO_ENABLED=0` so the binary is fully static with no glibc dependency.
