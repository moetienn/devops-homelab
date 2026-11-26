**English** | [Français](README.fr.md)

# DevOps Homelab

## Overview

A hands-on DevOps laboratory focused on Linux system administration, networking, infrastructure automation, application deployment, monitoring and security.

The objective is to progressively build a reliable, reproducible and automated infrastructure through practical implementations, real-world troubleshooting and technical documentation.

## Current Infrastructure

```mermaid
flowchart TD
    A["Windows Host - Hyper-V"]
    B["WSL 2 - Administration"]
    C["External Virtual Switch"]
    D["Local Network - DHCP"]
    E["Ubuntu Server 24.04 LTS"]
    F["OpenSSH"]
    G["UFW Firewall"]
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

## Technology Stack

| Technology | Purpose |
|---|---|
| Ubuntu Server 24.04 LTS | Linux server environment |
| Microsoft Hyper-V | Infrastructure virtualization |
| WSL 2 | Administration environment |
| PowerShell | Infrastructure provisioning |
| Bash | Linux administration and automation |
| OpenSSH | Secure remote administration |
| UFW | Host-based firewall |
| Avahi / mDNS | Local hostname resolution |
| Git / GitHub | Version control and documentation |

## Completed Milestones

### Infrastructure Provisioning

- Automated Hyper-V virtual machine provisioning using PowerShell.
- Automated external virtual switch provisioning.
- Infrastructure prerequisite validation and error handling.
- Existing resource protection.
- Repeated switch provisioning without unnecessary modifications.

### Linux System Administration

- Ubuntu Server installation and initial configuration.
- Remote administration through SSH.
- System package management and updates.

### Networking

- Diagnosis of connectivity issues between WSL 2 and Hyper-V.
- Migration from the Default Switch to a dedicated external virtual switch.
- WSL 2 mirrored networking configuration.
- Dynamic IP allocation through DHCP.
- Local hostname resolution using mDNS.

### Security

- ED25519 SSH key-based authentication.
- SSH server configuration hardening.
- Disabled remote root login and password authentication.
- Restricted SSH access to the authorized local IPv4 subnet.
- UFW firewall configuration automation using Bash.
- Repeated execution without duplicate firewall rules.
- Positive and negative SSH authentication testing.

## Automation Scripts

| Script | Description |
|---|---|
| [New-LabSwitch.ps1](infrastructure/hyperv/New-LabSwitch.ps1) | External Hyper-V switch provisioning |
| [New-LabVM.ps1](infrastructure/hyperv/New-LabVM.ps1) | Hyper-V virtual machine provisioning |
| [configure-ufw.sh](configurations/firewall/configure-ufw.sh) | Linux firewall configuration automation |

## Repository Structure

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
│   └