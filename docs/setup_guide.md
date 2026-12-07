# Infrastructure Setup Guide

This guide details the steps to deploy the multi-cluster demonstration environment on Google Cloud Platform.

## 1. Prerequisites

Ensure you have the following tools installed on your local machine:

* **Google Cloud CLI (`gcloud`)**: Authenticated and configured on your project.
* **Terraform** (>= 1.3.0).
* **Ansible** (>= 2.10).
* **Flux CLI** (>= 2.0).
* **SSH Key**: A default RSA key (`~/.ssh/id_rsa`) must exist for VM access.

### GCP Authentication

```bash
gcloud auth login
gcloud auth application-default login
```

## 2. Infrastructure Deployment (Terraform)

This step provisions the network foundation (VPC, Peering, NAT) and the Kubernetes clusters (GCE VMs or managed GKE clusters).

1. Choose your infrastructure pattern:
   * `gce-classic`: VMs with manual installation via Ansible (Default).
   * `gke-standard`: GKE Standard clusters.
   * `gke-autopilot`: GKE Autopilot clusters.

2. Initialize and apply configuration via the Makefile:

   ```bash
   # For default pattern (GCE)
   make infra-create

   # For a specific pattern (e.g., GKE Autopilot)
   make infra-create PATTERN=gke-autopilot
   ```

## 3. Kubernetes Installation (Only for gce-classic)

If you chose the `gce-classic` pattern, you must install Kubernetes manually on the VMs.

1. Run the installation via Ansible:

   ```bash
   make k8s-install
   ```

   This playbook installs Containerd, Kubeadm and configures the clusters.

## 4. Access and Kubeconfig Configuration

To control both clusters from your workstation, we provide a helper script that fetches, cleans, and merges
configurations.

1. Run the script:

   ```bash
   ./scripts/fetch_kubeconfigs.sh
   ```

   This script will:
   * Download `admin.conf` files from masters via SSH.
   * Rename contexts to `paris` and `amsterdam` to avoid conflicts.
   * Merge them into your current local `~/.kube/config`.

2. Verify access:

   ```bash
   kubectl get nodes --context paris
   kubectl get nodes --context amsterdam
   ```

## 6. Local DNS Setup (Optional)

To access Control Planes via their internal FQDNs (`cp.paris.internal`) from your machine (useful for API access):

```bash
make dns-local
```

## 7. Cilium & Cluster Mesh Preparation

Before installing Cilium, we must generate a shared Certificate Authority (CA) to enable mTLS between clusters.

1. Generate the CA and create Kubernetes Secrets:

   ```bash
   make certs-generate
   ```

2. (Optional) Initial Cilium Install:
   You can install Cilium manually via the script to verify the cluster is Ready, or let Flux do it later.

   ```bash
   make cilium-install
   ```

## 8. GitOps Bootstrap (Flux)

Once the infrastructure is ready, we hand over management to Flux CD.

Please refer to the [Flux Bootstrap Guide](flux_bootstrap.md) to initialize Flux on both clusters.
