[English](../../en/networking/mdns-configuration.md) | **Français**

# Résolution locale des noms d'hôtes avec mDNS

## Objectif

Permettre l'accès à la machine virtuelle Ubuntu Server à partir de son nom d'hôte, sans dépendre d'une adresse IP statique ni d'une configuration du routeur.

## Problème initial

La machine virtuelle Ubuntu Server reçoit dynamiquement son adresse IPv4 via DHCP.

Bien que la connectivité SSH ait été établie avec succès, l'utilisation directe d'une adresse IP introduisait une dépendance au bail DHCP actuel.

Deux solutions alternatives ont été envisagées :

- Configurer une adresse IP statique.
- Configurer une réservation DHCP sur le routeur.

L'administration du routeur était inaccessible et la plage d'adresses attribuées par DHCP ne pouvait pas être vérifiée. L'attribution d'une adresse IP statique pouvait donc provoquer un conflit d'adresses.

Une tentative de résolution de `devops-server-01.home` via le DNS conventionnel a également échoué avec une réponse NXDOMAIN.

Multicast DNS (mDNS) a été retenu comme solution alternative.

## Environnement technique

| Composant | Configuration |
|---|---|
| Serveur | Ubuntu Server 24.04 LTS |
| Client d'administration | Ubuntu sur WSL 2 |
| Nom d'hôte | devops-server-01 |
| Nom d'hôte mDNS | devops-server-01.local |
| Sous-réseau local | 192.168.1.0/24 |
| Adresse multicast IPv4 | 224.0.0.251 |
| Protocole | UDP |
| Port | 5353 |
| Implémentation mDNS | Avahi |

## Configuration du serveur

Installer Avahi sur Ubuntu Server :

```bash
sudo apt install avahi-daemon
```

Vérifier le service :

```bash
systemctl status avahi-daemon
```

Avahi annonce le nom d'hôte du serveur sur le réseau local à l'aide de mDNS.

### Configuration du pare-feu

Une règle explicite a été ajoutée au pare-feu afin d'autoriser le trafic mDNS IPv4 provenant du sous-réseau local :

```bash
sudo ufw allow from 192.168.1.0/24 \
    to 224.0.0.251 port 5353 proto udp
```

Cette règle est également intégrée au script d'automatisation de la configuration du pare-feu.

Script : [configure-ufw.sh](../../../configurations/firewall/configure-ufw.sh)

## Configuration du client

Installer les paquets nécessaires dans l'environnement d'administration WSL 2 :

```bash
sudo apt install libnss-mdns avahi-daemon avahi-utils
```

Ces paquets fournissent :

- `avahi-daemon` : service mDNS.
- `libnss-mdns` : intégration au mécanisme de résolution de noms de Linux.
- `avahi-utils` : outils de diagnostic.

## Résolution du nom d'hôte

Vérifier la résolution du nom d'hôte à l'aide du résolveur système :

```bash
getent ahostsv4 devops-server-01.local
```

Il est également possible d'interroger directement Avahi :

```bash
avahi-resolve-host-name -4 devops-server-01.local
```

Les deux méthodes ont permis de résoudre le nom d'hôte du serveur vers son adresse IPv4 actuelle.

## Configuration du client SSH

Une configuration SSH dédiée a été créée dans `~/.ssh/config` :

```sshconfig
Host devops-server-01
    HostName devops-server-01.local
    User devops
    Port 22
    AddressFamily inet
    IdentityFile ~/.ssh/id_ed25519_homelab
    IdentitiesOnly yes
```

Le serveur est désormais accessible avec la commande suivante :

```bash
ssh devops-server-01
```

Le client SSH résout le nom d'hôte avant d'établir la connexion.

L'utilisation d'IPv4 est explicitement définie afin de correspondre à la politique actuelle du pare-feu pour SSH.

## Résultats des tests

| Test | Résultat |
|---|---|
| Résolution du nom d'hôte via Avahi | Réussi |
| Résolution via le résolveur système | Réussi |
| Connexion SSH via le nom d'hôte mDNS | Réussi |
| Connexion SSH via l'alias configuré | Réussi |
| Connectivité après automatisation du pare-feu | Réussi |
| Résolution après un changement effectif d'adresse DHCP | Non testé |

## Avantages

- Aucune dépendance à une adresse IP statique configurée manuellement.
- Aucune configuration du routeur nécessaire.
- Simplification de l'administration distante.
- Compatibilité avec l'attribution dynamique des adresses IPv4.
- Identification du serveur par un nom lisible.

## Limitations actuelles

- mDNS est principalement destiné aux communications sur le lien réseau local.
- Le réseau doit prendre en charge le trafic multicast.
- L'implémentation actuelle a été validée sur un seul sous-réseau local en IPv4.
- La résolution après un changement effectif d'adresse DHCP n'a pas encore été testée.
- mDNS n'est pas un mécanisme de résolution de noms authentifié et ne remplace pas la vérification des clés d'hôte SSH.

## Améliorations futures

- Infrastructure DNS centralisée pour les déploiements plus importants.
- Automatisation de la validation de la résolution des noms d'hôtes.
- Gestion de configuration avec Ansible.

## Documentation associée

- [Installation d'Ubuntu Server](../linux/ubuntu-server-installation.md)
- [Résolution de l'incident réseau WSL et Hyper-V](../troubleshooting/wsl-hyperv-connectivity.md)
- [Durcissement SSH et configuration du pare-feu](../security/ssh-hardening.md)
