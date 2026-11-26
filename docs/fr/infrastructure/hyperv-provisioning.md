[English](../../en/infrastructure/hyperv-provisioning.md) | **Français**

# Provisionnement de l'infrastructure Hyper-V

## Objectif

Automatiser le provisionnement d'une machine virtuelle Linux et de son infrastructure réseau virtuelle à l'aide de PowerShell et Microsoft Hyper-V.

## Environnement technique

- Système hôte Windows avec Hyper-V activé.
- WSL 2 comme environnement d'administration.
- Image d'installation Ubuntu Server 24.04 LTS.
- PowerShell.
- Interface réseau Ethernet physique.

## Architecture de l'infrastructure

Le provisionnement de l'infrastructure est réparti entre deux scripts PowerShell indépendants.

| Script | Responsabilité |
|---|---|
| New-LabSwitch.ps1 | Provisionnement du switch virtuel externe |
| New-LabVM.ps1 | Provisionnement de la machine virtuelle |

Cette séparation des responsabilités permet de maintenir et de valider indépendamment chaque composant de l'infrastructure.

## Configuration du switch virtuel

| Ressource | Configuration |
|---|---|
| Nom du switch | DevOps-External |
| Type de switch | External |
| Interface physique | Ethernet |
| Accès du système hôte | Activé |
| Sous-réseau local | 192.168.1.0/24 |
| Attribution des adresses IP | DHCP |

Le switch virtuel externe a remplacé le Default Switch de Hyper-V à la suite d'un incident de connectivité entre WSL 2 et la machine virtuelle.

Consulter la documentation sur la [résolution de l'incident réseau WSL et Hyper-V](../troubleshooting/wsl-hyperv-connectivity.md) pour davantage d'informations.

## Configuration de la machine virtuelle

| Ressource | Configuration |
|---|---|
| Nom de la VM | devops-server-01 |
| Génération | 2 |
| Processeurs | 4 vCPU |
| Mémoire au démarrage | 4 Gio |
| Disque virtuel | 80 Gio, allocation dynamique |
| Réseau | DevOps-External |
| Secure Boot | Activé |
| Modèle Secure Boot | MicrosoftUEFICertificateAuthority |

## Provisionnement du switch virtuel

Script : [New-LabSwitch.ps1](../../../infrastructure/hyperv/New-LabSwitch.ps1)

Le script réalise les opérations suivantes :

1. Récupération de l'interface réseau physique.
2. Vérification de l'existence du switch virtuel.
3. Validation de la disponibilité de l'interface physique.
4. Validation de la configuration d'un switch existant.
5. Création du switch virtuel externe si nécessaire.
6. Gestion des erreurs de provisionnement.

### Comportement idempotent

| État initial | Comportement |
|---|---|
| Interface physique indisponible | Déclenchement d'une exception |
| Switch virtuel absent | Création du switch |
| Switch existant et conforme | Succès sans modification |
| Switch existant mais non conforme | Déclenchement d'une exception |

Le script ne remplace ni ne modifie automatiquement un switch existant dont la configuration est incorrecte.

## Provisionnement de la machine virtuelle

Script : [New-LabVM.ps1](../../../infrastructure/hyperv/New-LabVM.ps1)

Le script réalise les opérations suivantes :

1. Validation des prérequis de l'infrastructure.
2. Création du répertoire de stockage si nécessaire.
3. Création de la machine virtuelle et de son disque virtuel.
4. Configuration des processeurs virtuels.
5. Association de l'image ISO d'installation Ubuntu.
6. Configuration du Secure Boot UEFI.
7. Configuration de l'ordre de démarrage.
8. Démarrage de la machine virtuelle.

## Sécurité et gestion des erreurs

Les scripts de provisionnement implémentent :

- La validation de l'interface réseau physique.
- La validation de la disponibilité et de la configuration du switch virtuel.
- La vérification de la disponibilité de l'image ISO.
- La validation du répertoire de stockage.
- La détection des machines virtuelles existantes.
- La protection des disques virtuels existants.
- La gestion des exceptions avec try/catch.
- L'arrêt immédiat en cas d'erreur avec ErrorActionPreference.

Les ressources existantes ne sont pas automatiquement supprimées ou remplacées.

## Exécution

Exécuter les scripts depuis une session PowerShell administrateur sur le système hôte Windows, dans l'ordre suivant :

1. New-LabSwitch.ps1
2. New-LabVM.ps1

Depuis la racine du repository :

```powershell
.\infrastructure\hyperv\New-LabSwitch.ps1
.\infrastructure\hyperv\New-LabVM.ps1
```

Le script de provisionnement de la machine virtuelle est destiné au déploiement initial et refuse la présence d'une machine virtuelle portant le même nom.

La création d'un switch virtuel externe peut temporairement interrompre la connectivité réseau du système hôte.

## Résultats des tests

Validation réalisée le 26 novembre 2026.

### Provisionnement du switch virtuel

| Test | Résultat |
|---|---|
| Validation de la configuration du switch externe | Réussi |
| Validation de l'interface physique associée | Réussi |
| Validation de l'accès du système hôte | Réussi |
| Détection d'un switch existant | Réussi |
| Deux exécutions consécutives | Réussi |
| Préservation du switch existant | Réussi |
| Connectivité SSH après exécution | Réussi |
| Création d'un nouveau switch avec le script | Non testé |
| Détection d'un switch non conforme | Non testé |
| Détection d'une interface physique inexistante | Non testé |

Le switch externe a initialement été créé manuellement. Le script d'automatisation a ensuite été validé sur la configuration existante.

### Provisionnement de la machine virtuelle

| Test | Résultat |
|---|---|
| Validation syntaxique PowerShell | Réussi |
| Provisionnement de la VM | Réussi |
| Configuration des processeurs | Réussi |
| Configuration de la mémoire au démarrage | Réussi |
| Configuration du disque virtuel dynamique | Réussi |
| Association de l'image ISO | Réussi |
| Configuration du Secure Boot | Réussi |
| Configuration de l'ordre de démarrage | Réussi |
| Configuration initiale de l'interface réseau | Réussi |
| Protection contre les doublons de VM | Réussi |
| Préservation de la VM existante | Réussi |
| Provisionnement complet avec le switch externe | Non testé |

Les premiers tests de provisionnement de la machine virtuelle ont été réalisés avec le Default Switch. La machine virtuelle a ensuite été migrée vers le switch externe dédié.

## Limitations actuelles

- Les valeurs de configuration sont actuellement définies en dur.
- L'installation d'Ubuntu est manuelle.
- Le retour arrière automatique n'est pas implémenté.
- Le provisionnement de la machine virtuelle n'est pas entièrement idempotent.
- Le provisionnement du switch virtuel ne corrige pas automatiquement les configurations existantes incorrectes.
- La validation post-déploiement est réalisée manuellement.
- Tous les scénarios d'échec des prérequis n'ont pas été testés.
- Le provisionnement complet dans un environnement vierge avec les deux scripts n'a pas encore été testé.

## Améliorations futures

- Paramétrage du provisionnement.
- Automatisation de la validation post-déploiement.
- Amélioration de la gestion des erreurs et du retour arrière.
- Provisionnement idempotent des machines virtuelles.
- Automatisation des tests d'infrastructure.
- Automatisation de l'installation d'Ubuntu avec Autoinstall et cloud-init.
- Gestion de configuration avec Ansible.

## Documentation associée

- [Installation d'Ubuntu Server](../linux/ubuntu-server-installation.md)
- [Résolution de l'incident réseau WSL et Hyper-V](../troubleshooting/wsl-hyperv-connectivity.md)
- [Configuration mDNS](../networking/mdns-configuration.md)
- [Durcissement SSH et configuration du pare-feu](../security/ssh-hardening.md)