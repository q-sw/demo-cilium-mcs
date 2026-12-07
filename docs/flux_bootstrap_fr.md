# Guide de Bootstrap Flux CD

Ce guide explique comment installer et initialiser (bootstrap) Flux CD sur les deux clusters (`paris` et `newyork`) en
utilisant la méthode générique Git.

## Pré-requis

* **Flux CLI** installée (`flux --version`).
* **Contextes Kubectl** configurés (`paris`, `newyork`).
* **Clé SSH** avec accès en écriture au dépôt Git.
* **URL du dépôt Git** (format SSH recommandé).

## Structure des Dossiers

La configuration Flux sera stockée dans :

```text
flux/
├── clusters/
│   ├── paris/          # Configuration Flux pour le cluster Paris
│   └── newyork/        # Configuration Flux pour le cluster New York
├── infrastructure/     # Composants d'infrastructure (Cilium)
└── apps/               # Applications (Demo App)
```

## Commandes de Bootstrap

Exécutez les commandes suivantes depuis la racine du dépôt.

### 1. Cluster Paris

Remplacez `<VOTRE_URL_GIT>` par l'URL de votre dépôt (ex: `ssh://git@github.com/utilisateur/demo-multi-cluster.git`).

```bash
flux bootstrap git \
  --url=<VOTRE_URL_GIT> \
  --branch=main \
  --path=flux/clusters/paris \
  --context=paris
```

Cette commande va :

1. Installer les composants Flux dans le namespace `flux-system` sur le cluster `paris`.
2. Générer les manifestes et les commiter dans `clusters/paris/` sur la branche `main`.
3. Configurer le Secret `flux-system` avec la clé de déploiement SSH.

### 2. Cluster New York

```bash
flux bootstrap git \
  --url=<VOTRE_URL_GIT> \
  --branch=main \
  --path=flux/clusters/newyork \
  --context=newyork
```

## Vérification

Vérifiez que Flux fonctionne correctement sur les deux clusters :

```bash
flux get kustomizations --context paris
flux get kustomizations --context newyork
```

Vous devriez voir une kustomization `flux-system` dans l'état `Ready`.
