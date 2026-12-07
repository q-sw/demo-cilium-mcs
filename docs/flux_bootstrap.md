# Flux CD Bootstrap Guide

This guide explains how to install and bootstrap Flux CD on both clusters (`paris` and `amsterdam`) using the generic Git
provider method.

## Prerequisites

* **Flux CLI** installed (`flux --version`).
* **Kubectl contexts** configured (`paris`, `amsterdam`).
* **SSH Key** with write access to the Git repository.
* **Git Repository URL** (SSH format recommended).

## Directory Structure

Flux configuration will be stored in:

```text
flux/
├── clusters/
│   ├── paris/          # Flux configuration for Paris cluster
│   └── amsterdam/      # Flux configuration for Amsterdam cluster
├── infrastructure/     # Infrastructure components (Cilium)
└── apps/               # Applications (Demo App)
```

## Bootstrap Commands

Run the following commands from the root of the repository.

### 1. Cluster Paris

Replace `<YOUR_GIT_URL>` with your repository URL (e.g., `ssh://git@github.com/username/demo-multi-cluster.git`).

```bash
flux bootstrap git \
  --url=<YOUR_GIT_URL> \
  --branch=main \
  --path=flux/clusters/paris \
  --context=paris
```

This command will:

1. Install Flux components in the `flux-system` namespace on the `paris` cluster.
2. Generate manifests and commit them to `clusters/paris/` in the `main` branch.
3. Configure the `flux-system` Secret with the SSH deploy key.

### 2. Cluster Amsterdam

```bash
flux bootstrap git \
  --url=<YOUR_GIT_URL> \
  --branch=main \
  --path=flux/clusters/amsterdam \
  --context=amsterdam
```

## Verification

Check that Flux is running correctly on both clusters:

```bash
flux get kustomizations --context paris
flux get kustomizations --context amsterdam
```

You should see a `flux-system` kustomization in `Ready` state.
