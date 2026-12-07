# Demo Cilium Multi-Cluster Kubernetes (GCP + FluxCD)

> 🇺🇸 **English version available**: [README.md](README.md)

Ce projet démontre comment provisionner, interconnecter et gérer plusieurs clusters Kubernetes à travers différentes
régions en utilisant **Google Cloud Platform (GCP)**, **Cilium Cluster Mesh**, et **FluxCD** pour la gestion GitOps.

Il implémente l'**API MCS (Multi-Cluster Services)** pour la découverte globale des services et la **Gateway API Cilium** pour l'accès externe.

![demo-arch](./docs/demo-arch.png)

## Architecture

* **Infrastructure** : GCP (Google Cloud Platform).
* **Modèles de déploiement supportés** :
  * `gce-classic` (VMs GCE + Kubeadm + Load Balancer Envoy) - *Défaut*
  * `gke-standard` (Clusters GKE managés)
  * `gke-autopilot` (Clusters GKE Autopilot)
* **Réseau** :
  * 2 VPCs (Paris & Amsterdam) connectés via **VPC Peering**.
  * **CNI** : Cilium (avec Cluster Mesh activé et MCS API).
* **GitOps** : FluxCD gérant les composants d'infrastructure et les applications.

## Structure des Dossiers

* `init/` : Code d'amorçage.
  * `terraform/` : Infrastructure as Code modulaire (Référence de `02_demo-multi-cluster`).
  * `ansible/` : Gestion de configuration pour VMs (GCE uniquement).
  * `cilium/` : Scripts de bootstrap manuel pour Cilium (Référence de `01_demo-cilium-mcs`).
* `flux/` : Configuration GitOps (Référence de `01_demo-cilium-mcs`).
* `app/` : Application de démo (Go) et Chart Helm (Référence de `01_demo-cilium-mcs`).
* `scripts/` : Scripts utilitaires pour l'installation et la génération de démo.
* `mk/` : Modules du Makefile pour une gestion simplifiée.

## Démarrage Rapide

Un `Makefile` modulaire est fourni. Vous pouvez choisir votre pattern d'infrastructure via la variable `PATTERN`.

### 1. Initialiser l'Infrastructure (Terraform)

```bash
# Par défaut (gce-classic)
make infra-create

# Pour GKE Standard
# make infra-create PATTERN=gke-standard
```

### 2. Installer Kubernetes (Uniquement pour gce-classic)

```bash
make k8s-install
```

### 3. Configurer l'Accès & la Connectivité

```bash
# Récupérer et fusionner les Kubeconfigs
make kubeconfig

# Générer la CA partagée pour Cilium Cluster Mesh
make certs-generate

# Mettre à jour /etc/hosts local avec les IPs Publiques
make dns-local

# Installer les CRDs Gateway API
make gateway-api-install
```

### 4. Initialiser Cilium

Avant que FluxCD ne prenne le relais, nous initialisons Cilium sur les deux clusters.

```bash
# Initialiser Cilium à Paris
helm upgrade --install kube-system-cilium cilium/cilium \
    --version 1.19.1 --namespace kube-system --kube-context paris \
    -f init/cilium/values-paris.yaml

# Initialiser Cilium à Amsterdam
helm upgrade --install kube-system-cilium cilium/cilium \
    --version 1.19.1 --namespace kube-system --kube-context amsterdam \
    -f init/cilium/values-amsterdam.yaml
```

### 5. Bootstrap FluxCD

Initialiser Flux CD sur les deux clusters pour gérer la configuration via GitOps.

```bash
# Paris
flux bootstrap git --url=ssh://git@github.com/${GITHUB_USERNAME}/${REPO_NAME}.git \
    --branch=main --path=flux/clusters/paris --private-key-file ${KEY_PATH} \
    --context paris

# Amsterdam
flux bootstrap git --url=ssh://git@github.com/${GITHUB_USERNAME}/${REPO_NAME}.git \
    --branch=main --path=flux/clusters/amsterdam --private-key-file ${KEY_PATH} \
    --context amsterdam
```

## Vérification et Tests

### Vérifier le Cluster Mesh et l'API MCS

1. **Vérifier le statut du Cluster Mesh** :
   ```bash
   cilium clustermesh status --context paris
   ```

2. **Vérifier les ressources MCS** :
   ```bash
   kubectl get serviceexports --context paris
   kubectl get serviceimports --context paris
   ```

3. **Tester la résolution DNS globale** :
   ```bash
   kubectl --context paris exec -it deploy/toolbox -- dig +short demo-app.default.svc.clusterset.local
   ```

4. **Tester la connectivité multi-cluster** :
   ```bash
   kubectl --context paris exec deploy/toolbox -- curl -s demo-app.default.svc.clusterset.local/api | jq '.'
   ```

### Vérifier les Network Policies avec Hubble

Observez le trafic bloqué par la politique `deny-ingress-from-amsterdam` :

```bash
# Terminal 1 : Surveiller Hubble
hubble observe --label app=demo-app --verdict DROPPED --type policy-verdict

# Terminal 2 : Tenter un accès depuis Amsterdam
kubectl --context amsterdam exec deploy/toolbox -- curl --connect-timeout 2 -s demo-app.default.svc.clusterset.local/api
```

## Documentation

Pour plus de détails, veuillez vous référer au dossier `docs/` :
- [Spécifications de Conception](docs/design_spec.md)
- [Guide de Bootstrap Flux](docs/flux_bootstrap.md)
- [Guide d'Installation](docs/setup_guide.md)
