[English](README.md) | **Français**

# DevOps Homelab

## Présentation

Un laboratoire DevOps pratique axé sur l'administration système Linux, le réseau, l'automatisation des infrastructures, le déploiement d'applications, la supervision et la sécurité.

L'objectif est de construire progressivement une infrastructure fiable, reproductible et automatisée à travers des réalisations pratiques, la résolution d'incidents réels et la documentation technique.

## Infrastructure actuelle

```mermaid
flowchart TD
    A["Hôte Windows - Hyper-V"]
    B["WSL 2 - Administration"]
    C["DevOps-External - Switch virtuel"]
    D["Réseau local - DHCP"]
    E["Ubuntu Server 24.04 LTS"]
    F["OpenSSH"]
    G["Pare-feu UFW"]
    H["Avahi - mDNS"]
    A --> B
    A --> C
    B --- D
    C --- D
    C --- E
    E --> F
    E --> G
    E --> H
```

## Technologies utilisées

| Technologie | Utilisation |
|---|---|
| Ubuntu Server 24.04 LTS | Environnement serveur Linux |
| Microsoft Hyper-V | Virtualisation de l'infrastructure |
| WSL 2 | Environnement d'administration |
| PowerShell | Provisionnement de l'infrastructure |
| Bash | Administration et automatisation Linux |
| OpenSSH | Administration distante sécurisée |
| UFW | Pare-feu local du serveur |
| Avahi / mDNS | Résolution locale des noms d'hôtes |
| Git / GitHub | Gestion de versions et documentation |

## Réalisations

### Provisionnement de l'infrastructure

- Provisionnement automatisé d'une machine virtuelle Hyper-V avec PowerShell.
- Script de provisionnement d'un switch virtuel externe, testé sur un switch existant.
- Validation des prérequis et gestion des erreurs.
- Protection des ressources existantes.
- Réexécution du script de provisionnement du switch sans modification inutile.

### Administration système Linux

- Installation et configuration initiale d'Ubuntu Server.
- Administration distante via SSH.
- Gestion et mise à jour des paquets système.

### Réseau

- Diagnostic des problèmes de connectivité entre WSL 2 et Hyper-V.
- Migration du Default Switch vers un switch virtuel externe dédié.
- Configuration du mode réseau Mirrored de WSL 2.
- Attribution dynamique des adresses IP via DHCP.
- Résolution locale des noms d'hôtes avec mDNS.

### Sécurité

- Authentification SSH par clé Ed25519.
- Durcissement de la configuration du serveur SSH.
- Désactivation de la connexion distante root et de l'authentification par mot de passe.
- Restriction des accès SSH au sous-réseau IPv4 local autorisé.
- Automatisation de la configuration du pare-feu UFW avec Bash.
- Exécutions répétées sans duplication des règles du pare-feu.
- Tests positifs et négatifs de l'authentification SSH.

## Scripts d'automatisation

| Script | Description |
|---|---|
| [New-LabSwitch.ps1](infrastructure/hyperv/New-LabSwitch.ps1) | Provisionnement du switch externe Hyper-V |
| [New-LabVM.ps1](infrastructure/hyperv/New-LabVM.ps1) | Provisionnement de la machine virtuelle Hyper-V |
| [configure-ufw.sh](configurations/firewall/configure-ufw.sh) | Automatisation de la configuration du pare-feu Linux |

## Structure du repository

```text
devops-homelab/
├── infrastructure/
│   └── hyperv/
│       ├── New-LabSwitch.ps1
│       └── New-LabVM.ps1
├── configurations/
│   ├── firewall/
│   │   └── configure-ufw.sh
│   └── ssh/
│       └── 00-hardening.conf
├── docs/
│   ├── en/
│   └── fr/
├── README.md
├── README.fr.md
├── LICENSE
└── .gitignore
```

## Documentation

La documentation technique est disponible en français et en anglais.

Chaque document présente les choix d'implémentation, les procédures de configuration, les résultats des tests, les limitations connues et les améliorations possibles.

### Infrastructure

- [Provisionnement de l'infrastructure Hyper-V](docs/fr/infrastructure/hyperv-provisioning.md)

### Linux

- [Installation d'Ubuntu Server](docs/fr/linux/ubuntu-server-installation.md)

### Réseau

- [Résolution locale des noms d'hôtes avec mDNS](docs/fr/networking/mdns-configuration.md)

### Sécurité

- [Durcissement SSH et configuration du pare-feu](docs/fr/security/ssh-hardening.md)

### Résolution d'incidents

- [Résolution d'un incident réseau entre WSL 2 et Hyper-V](docs/fr/troubleshooting/wsl-hyperv-connectivity.md)

## Feuille de route

### Phase 1 — Fondations de l'infrastructure

- [x] Provisionnement d'une machine virtuelle Hyper-V
- [x] Automatisation de l'infrastructure avec PowerShell
- [x] Installation d'Ubuntu Server

### Phase 2 — Fondations réseau et sécurité

- [x] Diagnostic et résolution des incidents réseau
- [x] Automatisation du switch virtuel externe
- [x] Administration distante via SSH
- [x] Durcissement SSH
- [x] Automatisation de la configuration du pare-feu
- [x] Résolution locale des noms d'hôtes
- [x] Documentation technique bilingue

### Phase 3 — Administration système Linux

- [ ] Gestion des processus et des ressources
- [ ] Gestion des services avec systemd
- [ ] Gestion des utilisateurs et des permissions
- [ ] Gestion des systèmes de fichiers et du stockage LVM
- [ ] Analyse des journaux système et résolution d'incidents
- [ ] Automatisation Bash avancée

### Phase 4 — Déploiement d'applications

- [ ] Déploiement d'une application backend
- [ ] Administration d'une base de données PostgreSQL
- [ ] Configuration d'un reverse proxy
- [ ] Gestion des services applicatifs

### Phases futures

- [ ] Conteneurisation avec Docker
- [ ] Pipelines CI/CD
- [ ] Gestion de configuration avec Ansible
- [ ] Supervision et observabilité
- [ ] Infrastructure as Code avec Terraform
- [ ] Orchestration de conteneurs avec Kubernetes
- [ ] Infrastructure cloud

## Principes d'ingénierie

- Automatiser les tâches d'infrastructure répétitives.
- Valider les configurations avant leur déploiement.
- Préserver les ressources existantes lorsque cela est possible.
- Appliquer le principe du moindre privilège et la défense en profondeur.
- Tester et documenter les modifications de l'infrastructure.
- Distinguer les comportements vérifiés des hypothèses non testées.
- Documenter les échecs, les limitations et les procédures de résolution d'incidents.

## État du projet

**En cours de développement.**

Les fondations de l'infrastructure, du réseau et de la sécurité sont opérationnelles. Le provisionnement automatisé de bout en bout dans un environnement vierge n'a pas encore été testé.

La prochaine phase sera consacrée à l'administration système Linux approfondie avant le déploiement d'applications.

## Licence

Ce projet est distribué sous la [licence MIT](LICENSE).
