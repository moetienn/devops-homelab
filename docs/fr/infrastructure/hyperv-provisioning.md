[English](../../en/infrastructure/hyperv-provisioning.md) | **Français**

# Provisionnement de machines virtuelles Hyper-V

## Objectif

Automatiser le provisionnement d'une machine virtuelle Linux à l'aide de PowerShell et de Microsoft Hyper-V.

## Environnement technique

- Hôte Windows avec Hyper-V activé.
- WSL 2 comme poste de travail et d'administration.
- Image d'installation Ubuntu Server 24.04 LTS.
- PowerShell.

## Configuration de la machine virtuelle

| Ressource | Configuration |
|---|---|
| Nom de la VM | devops-server-01 |
| Génération | 2 |
| Processeurs | 4 vCPU |
| Mémoire au démarrage | 4 Gio |
| Disque virtuel | 80 Gio, allocation dynamique |
| Réseau | Default Switch |
| Secure Boot | Activé |
| Modèle Secure Boot | MicrosoftUEFICertificateAuthority |

## Implémentation

Le script de provisionnement est disponible dans le fichier [`New-LabVM.ps1`](../../../infrastructure/hyperv/New-LabVM.ps1).

Le script réalise les opérations suivantes :

1. Validation des prérequis de l'infrastructure.
2. Création du répertoire de stockage si nécessaire.
3. Création de la machine virtuelle et de son disque virtuel.
4. Configuration des processeurs virtuels.
5. Montage de l'image ISO d'installation Ubuntu.
6. Configuration du Secure Boot UEFI.
7. Configuration de l'ordre de démarrage.
8. Démarrage de la machine virtuelle.

## Sécurité et gestion des erreurs

Le script intègre plusieurs mécanismes de protection :

- Vérification de l'existence de l'image ISO.
- Vérification du répertoire de stockage.
- Détection des machines virtuelles existantes.
- Vérification de l'existence du switch réseau virtuel.
- Protection des disques virtuels existants.
- Gestion des exceptions avec les blocs `try/catch`.
- Arrêt de l'exécution en cas d'erreur grâce à `ErrorActionPreference`.

Ces mécanismes permettent de limiter les risques de modification accidentelle d'une infrastructure existante.

## Exécution

Le script PowerShell doit être exécuté avec des privilèges administrateur depuis l'hôte Windows.

Les chemins de stockage et de l'image ISO doivent correspondre à la configuration de l'environnement local.

## Résultats des tests

Tests réalisés le 26 novembre 2026.

| Test | Résultat |
|---|---|
| Validation syntaxique PowerShell | Réussi |
| Provisionnement de la machine virtuelle | Réussi |
| Configuration des processeurs | Réussi |
| Configuration de la mémoire au démarrage | Réussi |
| Configuration du disque virtuel dynamique | Réussi |
| Montage de l'image ISO | Réussi |
| Configuration du Secure Boot | Réussi |
| Configuration de l'ordre de démarrage | Réussi |
| Configuration de l'adaptateur réseau | Réussi |
| Protection contre les doublons | Réussi |
| Préservation de la machine virtuelle existante | Réussi |

## Limitations actuelles

- Les valeurs de configuration sont actuellement définies en dur dans le script.
- L'installation d'Ubuntu reste manuelle.
- Aucun mécanisme de rollback automatique n'est implémenté.
- L'idempotence complète n'est pas encore implémentée.
- La validation post-déploiement est réalisée manuellement.
- Tous les scénarios d'échec des prérequis n'ont pas encore été testés.

## Améliorations futures

- Paramétrage dynamique du provisionnement.
- Automatisation de la validation post-déploiement.
- Amélioration de la gestion des erreurs.
- Implémentation d'un mécanisme de rollback.
- Mise en place d'une exécution idempotente.
- Automatisation de l'installation d'Ubuntu avec Autoinstall et cloud-init.