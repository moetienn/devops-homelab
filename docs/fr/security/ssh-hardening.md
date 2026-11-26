[English](../../en/security/ssh-hardening.md) | **Français**

# Durcissement SSH et configuration du pare-feu

## Objectif

Sécuriser l'administration distante de la machine virtuelle Ubuntu Server en imposant une authentification SSH par clé et en restreignant le trafic réseau entrant.

## Stratégie de sécurité

Le serveur implémente plusieurs couches de sécurité :

- Compte d'administration dédié non-root.
- Authentification SSH par clé ED25519.
- Clé privée protégée par une phrase secrète.
- Désactivation de l'authentification SSH par mot de passe.
- Désactivation de la connexion distante root.
- Restriction du trafic réseau entrant.
- Prise en charge d'IPv6 par le pare-feu.
- Mise à jour des paquets système.

## Génération des clés SSH

Une paire de clés SSH dédiée a été générée depuis l'environnement d'administration WSL 2 :

```bash
ssh-keygen -t ed25519 -f ~/.ssh/id_ed25519_homelab
```

La clé privée a été protégée par une phrase secrète.

La clé publique a été transférée sur le serveur avant de désactiver l'authentification par mot de passe :

```bash
ssh-copy-id -i ~/.ssh/id_ed25519_homelab.pub \
    devops@192.168.1.49
```

La clé privée reste sur le poste d'administration et ne doit jamais être publiée dans le repository.

## Durcissement du serveur SSH

Un fichier de configuration dédié a été créé :

`/etc/ssh/sshd_config.d/00-hardening.conf`

```text
PermitRootLogin no
PasswordAuthentication no
PubkeyAuthentication yes
KbdInteractiveAuthentication no
PermitEmptyPasswords no
MaxAuthTries 3
X11Forwarding no
```

Cette configuration est versionnée dans le repository :

[00-hardening.conf](../../../configurations/ssh/00-hardening.conf)

### Explication des directives

| Directive | Objectif |
|---|---|
| PermitRootLogin no | Désactiver la connexion distante directe en root |
| PasswordAuthentication no | Désactiver l'authentification par mot de passe |
| PubkeyAuthentication yes | Activer l'authentification par clé publique |
| KbdInteractiveAuthentication no | Désactiver l'authentification interactive |
| PermitEmptyPasswords no | Refuser les mots de passe vides |
| MaxAuthTries 3 | Limiter les tentatives d'authentification par connexion |
| X11Forwarding no | Désactiver le transfert X11, inutile dans cette infrastructure |

### Priorité des fichiers de configuration

La configuration cloud-init existante contenait une directive activant l'authentification par mot de passe.

Le nom `00-hardening.conf` a été choisi afin que ses directives soient traitées avant celles du fichier `50-cloud-init.conf`.

La configuration SSH effective a été inspectée afin de confirmer l'application des paramètres de sécurité souhaités.

## Validation de la configuration SSH

Valider la syntaxe avant de recharger le service :

```bash
sudo sshd -t
```

Inspecter la configuration effective :

```bash
sudo sshd -T
```

Recharger le service SSH :

```bash
sudo systemctl reload ssh
```

Une session SSH existante a été conservée pendant l'établissement d'une nouvelle connexion afin de limiter le risque de perdre l'accès distant.

### Tests d'authentification

Vérifier le fonctionnement de l'authentification par clé publique :

```bash
ssh devops-server-01
```

Vérifier que l'authentification par mot de passe est rejetée :

```bash
ssh -o PubkeyAuthentication=no \
    -o PreferredAuthentications=password \
    devops-server-01
```

Résultat attendu :

```text
Permission denied (publickey).
```

Les deux tests ont été réalisés avec succès.

## Configuration du pare-feu

UFW a été configuré afin de restreindre le trafic réseau entrant.

### Politiques par défaut

```bash
sudo ufw default deny incoming
sudo ufw default allow outgoing
sudo ufw default deny routed
```

### Trafic autorisé

| Source | Destination | Protocole | Port |
|---|---|---|---|
| 192.168.1.0/24 | Toute adresse locale | TCP | 22 |
| 192.168.1.0/24 | 224.0.0.251 | UDP | 5353 |

La règle SSH restreint l'administration distante au sous-réseau IPv4 autorisé.

La règle mDNS autorise explicitement la résolution locale des noms d'hôtes par multicast.

```bash
sudo ufw allow from 192.168.1.0/24 \
    to any port 22 proto tcp

sudo ufw allow from 192.168.1.0/24 \
    to 224.0.0.251 port 5353 proto udp
```

La prise en charge d'IPv6 par le pare-feu a été vérifiée dans `/etc/default/ufw`.

Le pare-feu a été activé et configuré pour démarrer automatiquement avec le système.

## Automatisation du pare-feu

La procédure manuelle de configuration du pare-feu a été automatisée en Bash.

Script : [configure-ufw.sh](../../../configurations/firewall/configure-ufw.sh)

Le script implémente :

- Une gestion stricte des erreurs Bash.
- La validation des privilèges root.
- La vérification de la disponibilité d'UFW.
- La validation de la configuration IPv6 du pare-feu.
- La centralisation des variables de configuration.
- La configuration des politiques par défaut.
- La restriction des règles SSH et mDNS.
- L'activation automatique du pare-feu.
- L'affichage du statut du pare-feu.

### Exécution

Transférer le script sur le serveur :

```bash
scp configurations/firewall/configure-ufw.sh \
    devops-server-01:~/
```

L'exécuter sur Ubuntu Server :

```bash
sudo bash ~/configure-ufw.sh
```

### Validation de l'idempotence

Le script a été exécuté deux fois consécutivement sur la configuration existante du pare-feu.

UFW a détecté les règles déjà présentes et a retourné :

```text
Skipping adding existing rule
```

Le pare-feu a conservé les deux mêmes règles explicites définies par l'utilisateur après les deux exécutions.

La connectivité SSH et la résolution des noms d'hôtes via mDNS sont restées fonctionnelles.

## Résultats des tests

Validation réalisée le 26 novembre 2026.

| Test | Résultat |
|---|---|
| Syntaxe de la configuration SSH | Réussi |
| Configuration SSH effective | Réussi |
| Authentification par clé publique | Réussi |
| Rejet de l'authentification par mot de passe | Réussi |
| Désactivation de la connexion root dans la configuration | Vérifié |
| Syntaxe du script Bash | Réussi |
| Exécution du script de configuration UFW | Réussi |
| Exécutions répétées sans duplication des règles | Réussi |
| Activation du pare-feu au démarrage | Vérifié |
| Connectivité SSH après configuration | Réussi |
| Résolution mDNS après configuration | Réussi |
| Rejet des connexions depuis un réseau non autorisé | Non testé |
| Test indépendant du filtrage IPv6 | Non testé |
| Automatisation UFW sur un serveur vierge | Non testé |

## Limitations actuelles

- L'automatisation du pare-feu préserve les règles existantes et ne supprime pas les éventuelles règles indésirables préexistantes.
- Les exécutions répétées évitent la duplication des règles identiques, mais ne garantissent pas une convergence complète de la configuration.
- Les paramètres du pare-feu sont actuellement spécifiques au réseau du laboratoire.
- La configuration du serveur SSH est déployée manuellement.
- Le filtrage depuis un réseau non autorisé n'a pas été testé indépendamment.
- Les règles intégrées à UFW ne sont pas gérées par le script d'automatisation.

## Améliorations futures

- Automatisation du déploiement de la configuration SSH.
- Paramétrage de la configuration du pare-feu.
- Gestion de configuration avec Ansible.
- Automatisation des tests de sécurité.
- Centralisation et supervision des journaux d'authentification.
- Détection et prévention des tentatives de connexion par force brute.

## Documentation associée

- [Installation d'Ubuntu Server](../linux/ubuntu-server-installation.md)
- [Résolution de l'incident réseau WSL et Hyper-V](../troubleshooting/wsl-hyperv-connectivity.md)
- [Configuration mDNS](../networking/mdns-configuration.md)
