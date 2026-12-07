# Guide de Mise en Place de l'Infrastructure

Ce guide détaille les étapes pour déployer l'environnement de démonstration multi-cluster sur Google Cloud Platform.

## 1. Pré-requis

Assurez-vous d'avoir installé les outils suivants sur votre machine locale :

* **Google Cloud CLI (`gcloud`)** : Authentifié et configuré sur votre projet.
* **Terraform** (>= 1.3.0).
* **Ansible** (>= 2.10).
* **Flux CLI** (>= 2.0).
* **Clé SSH** : Une clé RSA par défaut (`~/.ssh/id_rsa`) doit exister pour l'accès aux VMs.

### Authentification GCP

```bash
gcloud auth login
gcloud auth application-default login
```

## 2. Déploiement Infrastructure (Terraform)

Cette étape provisionne le socle réseau (VPC, Peering, NAT) et les clusters Kubernetes (VMs GCE ou clusters managés GKE).

1. Choisissez votre pattern d'infrastructure :
   * `gce-classic` : VMs avec installation manuelle via Ansible (Défaut).
   * `gke-standard` : Clusters GKE Standard.
   * `gke-autopilot` : Clusters GKE Autopilot.

2. Initialisez et appliquez la configuration via le Makefile :

   ```bash
   # Pour le pattern par défaut (GCE)
   make infra-create

   # Pour un pattern spécifique (ex: GKE Autopilot)
   make infra-create PATTERN=gke-autopilot
   ```

## 3. Installation Kubernetes (Uniquement pour gce-classic)

Si vous avez choisi le pattern `gce-classic`, vous devez installer Kubernetes manuellement sur les VMs.

1. Lancez l'installation via Ansible :

   ```bash
   make k8s-install
   ```

   Ce playbook installe Containerd, Kubeadm et configure les clusters.

## 4. Accès et Configuration Kubeconfig

Pour piloter les deux clusters depuis votre poste, nous fournissons un script helper qui récupère,
nettoie et fusionne les configurations.

1. Lancez le script :

   ```bash
   ./scripts/fetch_kubeconfigs.sh
   ```

   Ce script va :
   * Télécharger les fichiers `admin.conf` depuis les masters via SSH.
   * Renommer les contextes en `paris` et `amsterdam` pour éviter les conflits.
   * Les fusionner dans votre `~/.kube/config` local.

2. Vérifiez l'accès :

   ```bash
   kubectl get nodes --context paris
   kubectl get nodes --context amsterdam
   ```

## 6. Configuration DNS Local (Optionnel)

Pour accéder aux Control Planes via leurs FQDN internes (`cp.paris.internal`) depuis votre machine (utile pour l'accès
API) :

```bash
make dns-local
```

## 7. Préparation Cilium & Cluster Mesh

Avant d'installer Cilium, nous devons générer une Autorité de Certification (CA) partagée pour activer le mTLS entre
les clusters.

1. Générez la CA et créez les Secrets Kubernetes :

   ```bash
   make certs-generate
   ```

2. (Optionnel) Installation Initiale Cilium :
   Vous pouvez installer Cilium manuellement via le script pour vérifier que le cluster est "Ready", ou laisser Flux
   le faire plus tard.

   ```bash
   make cilium-install
   ```

## 8. Bootstrap GitOps (Flux)

Une fois l'infrastructure prête, nous confions la gestion à Flux CD.

Veuillez vous référer au [Guide de Bootstrap Flux](flux_bootstrap_fr.md) pour initialiser Flux sur les deux clusters.
