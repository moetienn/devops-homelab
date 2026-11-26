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
    C["Switch virtuel externe"]
    D["Réseau local - DHCP"]
    E["Ubuntu Server 24.04 LTS"]
    F["OpenSSH"]
    G["Pare-feu UFW"]
    H["Avahi - mDNS"]

    A --> B
    A --> C
    B --> D
    C --> D
    C --> E
    D --> E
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
- Provisionnement automatisé d'un switch virtuel externe.
- Validation des prérequis et gestion des erreurs.
- Protection des ressources existantes.
- Réexécution du provisionnement du switch sans modification inutile.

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

- Authentification SSH par clé ED25519.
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