[English](../../en/troubleshooting/wsl-hyperv-connectivity.md) | **Français**

# Résolution d'un incident réseau entre WSL 2 et Hyper-V

## Contexte

Le laboratoire DevOps utilise Windows avec Hyper-V comme plateforme de virtualisation et WSL 2 comme environnement d'administration.

L'objectif était d'établir une connexion SSH depuis WSL 2 vers une machine virtuelle Ubuntu Server.

## Problème initial

La machine virtuelle Ubuntu Server était connectée au Default Switch de Hyper-V.

Windows pouvait communiquer avec la machine virtuelle, mais les connexions provenant de WSL 2 échouaient.

| Composant | Adresse IPv4 initiale |
|---|---|
| Machine virtuelle Ubuntu Server | 172.19.42.122/20 |
| WSL 2 | 172.21.183.246/20 |

## Diagnostic initial

Les outils suivants ont été utilisés pour analyser le problème de connectivité :

- `ip addr` : inspection des interfaces réseau et des adresses IP.
- `ip route` : inspection des tables de routage.
- `ping` : test de connectivité ICMP.
- `Test-NetConnection` : test de connectivité TCP depuis Windows.
- `ssh` : test d'administration distante.

### Résultats du diagnostic

| Source | Destination | Protocole | Résultat |
|---|---|---|---|
| Windows | Ubuntu Server | ICMP | Succès |
| Windows | Ubuntu Server | TCP 22 | Succès |
| WSL 2 | Ubuntu Server | ICMP | Timeout |
| WSL 2 | Ubuntu Server | TCP 22 | Timeout |

Ces résultats indiquaient que le service SSH était accessible depuis Windows et que le problème concernait spécifiquement le chemin réseau entre WSL 2 et la machine virtuelle.

WSL 2 et le Default Switch de Hyper-V utilisaient des segments réseau virtuels distincts.

## Première tentative : mode réseau Mirrored de WSL

WSL 2 a été reconfiguré afin d'utiliser le mode réseau Mirrored à la place du mode NAT par défaut.

La configuration suivante a été ajoutée au fichier `.wslconfig` de Windows :

```ini
[wsl2]
networkingMode=mirrored
```

WSL a été arrêté depuis PowerShell :

```powershell
wsl --shutdown
```

Après le redémarrage de WSL, son interface réseau était associée au réseau local physique.

Cependant, la connectivité vers la machine virtuelle à travers le Default Switch de Hyper-V restait indisponible.

Cette modification seule n'a donc pas résolu le problème.

## Solution finale : switch virtuel externe Hyper-V

Un switch virtuel externe dédié a été créé et associé à l'interface Ethernet physique.

Depuis une session PowerShell administrateur :

```powershell
New-VMSwitch `
    -Name "DevOps-External" `
    -NetAdapterName "Ethernet" `
    -AllowManagementOS $true
```

La machine virtuelle a ensuite été connectée au nouveau switch :

```powershell
Connect-VMNetworkAdapter `
    -VMName "devops-server-01" `
    -SwitchName "DevOps-External"
```

La machine virtuelle a obtenu une adresse IPv4 auprès du serveur DHCP du réseau local.

## Configuration réseau finale

| Composant | Configuration |
|---|---|
| Mode réseau WSL 2 | Mirrored |
| Switch Hyper-V | DevOps-External |
| Type de switch | External |
| Interface physique | Ethernet |
| Accès du système hôte | Activé |
| Sous-réseau local | 192.168.1.0/24 |
| IPv4 observée de WSL 2 | 192.168.1.23 |
| IPv4 observée d'Ubuntu Server | 192.168.1.49 |
| Attribution IP de la VM | DHCP |

Les adresses IP indiquées correspondent à la configuration observée et peuvent changer avec DHCP.

## Validation

La connectivité a été rétablie avec succès.

| Test | Résultat |
|---|---|
| Attribution d'une IPv4 du réseau local à la VM | Réussi |
| Connexion SSH depuis WSL 2 | Réussi |
| Administration distante du serveur | Réussi |
| Connexions SSH successives | Réussi |

## Automatisation de l'infrastructure

Après la résolution de l'incident, la procédure de provisionnement du switch externe a été automatisée avec PowerShell.

Script : [New-LabSwitch.ps1](../../../infrastructure/hyperv/New-LabSwitch.ps1)

Le script implémente :

- La validation de l'interface réseau physique.
- La détection d'un switch virtuel existant.
- La validation de la configuration du switch existant.
- Le provisionnement d'un switch externe.
- La gestion des erreurs.
- La réexécution sans modification lorsque la configuration existante est conforme.

Le scénario du switch existant a été validé par deux exécutions consécutives.

La création d'un nouveau switch avec le script n'a pas été testée, car la suppression du switch actuellement utilisé pourrait perturber la connectivité réseau.

## Enseignements tirés

- Une connectivité fonctionnelle depuis un environnement ne garantit pas son fonctionnement depuis un autre.
- Les switches virtuels et les frontières NAT doivent être pris en compte lors du diagnostic d'une infrastructure virtualisée.
- Tester séparément les protocoles ICMP et TCP permet de mieux isoler un problème de connectivité.
- Les modifications d'infrastructure doivent être validées avant d'être automatisées.
- L'automatisation doit éviter les modifications inutiles des ressources existantes.

## Limitations actuelles

- La machine virtuelle dépend de DHCP.
- L'administration du routeur n'est pas accessible.
- Le mécanisme précis de filtrage ou de transfert des paquets responsable de l'incident initial n'a pas été isolé indépendamment.
- Le switch externe expose directement la machine virtuelle au réseau local, nécessitant des mesures de sécurité adaptées au niveau du serveur.

## Documentation associée

- [Provisionnement Hyper-V](../infrastructure/hyperv-provisioning.md)
- [Installation d'Ubuntu Server](../linux/ubuntu-server-installation.md)
- [Configuration mDNS](../networking/mdns-configuration.md)
- [Durcissement SSH et configuration du pare-feu](../security/ssh-hardening.md)