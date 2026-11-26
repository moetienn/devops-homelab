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

La configuration SSH effective a été inspectée afin de confirmer l