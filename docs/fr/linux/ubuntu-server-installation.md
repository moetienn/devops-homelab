[English](../../en/linux/ubuntu-server-installation.md) | **Français**

# Installation d'Ubuntu Server

## Objectif

Déployer une machine virtuelle Ubuntu Server constituant la base de l'infrastructure du laboratoire DevOps.

Ce serveur est destiné à héberger les futures applications, les outils d'automatisation, les services conteneurisés et les solutions de supervision.

## Environnement technique

| Composant | Configuration |
|---|---|
| Hyperviseur | Microsoft Hyper-V |
| Système d'exploitation | Ubuntu Server 24.04.5 LTS |
| Architecture | x86_64 |
| Processeurs virtuels | 4 vCPU |
| Mémoire au démarrage | 4 Gio |
| Disque virtuel | 80 Gio, allocation dynamique |
| Nom d'hôte | devops-server-01 |
| Poste d'administration | WSL 2 |

## Choix d'installation

- Installation standard d'Ubuntu Server.
- Absence d'environnement graphique.
- Configuration réseau basée sur DHCP.
- Installation du serveur OpenSSH pendant l'installation du système.
- Compte d'administration dédié non-root.
- Aucun paquet Snap serveur supplémentaire sélectionné.

L'utilisation d'un ensemble minimal de services permet d'installer et de configurer progressivement les composants de l'infrastructure selon les besoins du projet.

## Configuration initiale du système

Après l'installation, le serveur a été administré à distance via SSH.

La configuration initiale comprenait :

- Vérification des interfaces réseau et du routage.
- Configuration de l'authentification SSH par clé.
- Durcissement de la configuration SSH.
- Configuration du pare-feu UFW.
- Mise à jour des paquets système.
- Résolution locale du nom d'hôte avec mDNS.

## Gestion des paquets

L'index des paquets système a été actualisé et les mises à jour disponibles ont été installées à l'aide des commandes suivantes :

```bash
sudo apt update
apt list --upgradable
sudo apt upgrade
```

La nécessité d'un redémarrage a été vérifiée avec :

```bash
if [ -f /var/run/reboot-required ]; then
    cat /var/run/reboot-required
else
    echo "No reboot required"
fi
```

Aucun redémarrage n'a été nécessaire à la suite de cette procédure initiale de mise à jour.

## Résultats des tests

Validation réalisée le 26 novembre 2026.

| Test | Résultat |
|---|---|
| Installation du système d'exploitation | Réussi |
| Démarrage du système | Réussi |
| Connectivité réseau | Réussi |
| Attribution d'une adresse IP par DHCP | Réussi |
| Administration distante via SSH | Réussi |
| Mise à jour des paquets système | Réussi |

## Documentation associée

- [Provisionnement Hyper-V](../infrastructure/hyperv-provisioning.md)
- [Résolution de l'incident réseau WSL et Hyper-V](../troubleshooting/wsl-hyperv-connectivity.md)
- [Configuration mDNS](../networking/mdns-configuration.md)
- [Durcissement SSH et configuration du pare-feu](../security/ssh-hardening.md)

## Limitations actuelles

- L'installation du système d'exploitation est actuellement manuelle.
- La configuration initiale du système est partiellement automatisée.
- La configuration automatisée du stockage n'est pas encore implémentée.

## Améliorations futures

- Automatisation de l'installation avec Ubuntu Autoinstall.
- Configuration initiale du système avec cloud-init.
- Gestion de configuration avec Ansible.
- Automatisation de la validation post-installation.