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
    C["DevOps-External - Virtual Switch"]
    D["Local Network - DHCP"]
    E["Ubuntu Server 24.04 LTS"]
    F["OpenSSH"]
    G["UFW Firewall"]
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
- External virtual switch provisioning script, tested against an existing switch.
- Infrastructure prerequisite validation and error handling.
- Existing resource protection.
- Repeated switch script execution without unnecessary modifications.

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

- Ed25519 SSH key-based authentication.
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
│   └── fr/
├── README.md
├── README.fr.md
├── LICENSE
└── .gitignore
```

## Documentation

Technical documentation is available in both English and French.

Each document describes implementation choices, configuration procedures, validation results, known limitations and potential improvements.

### Infrastructure

- [Hyper-V infrastructure provisioning](docs/en/infrastructure/hyperv-provisioning.md)

### Linux

- [Ubuntu Server installation](docs/en/linux/ubuntu-server-installation.md)

### Networking

- [Local hostname resolution with mDNS](docs/en/networking/mdns-configuration.md)

### Security

- [SSH hardening and firewall configuration](docs/en/security/ssh-hardening.md)

### Troubleshooting

- [WSL 2 and Hyper-V connectivity troubleshooting](docs/en/troubleshooting/wsl-hyperv-connectivity.md)

## Roadmap

### Phase 1 — Infrastructure Foundation

- [x] Hyper-V virtual machine provisioning
- [x] PowerShell infrastructure automation
- [x] Ubuntu Server installation

### Phase 2 — Networking and Security Foundation

- [x] Network connectivity troubleshooting
- [x] External virtual switch automation
- [x] SSH remote administration
- [x] SSH security hardening
- [x] Firewall configuration automation
- [x] Local hostname resolution
- [x] Bilingual technical documentation

### Phase 3 — Linux System Administration

- [ ] Process and resource management
- [ ] Systemd service management
- [ ] User and permission management
- [ ] Filesystems and LVM storage management
- [ ] System logging and troubleshooting
- [ ] Advanced Bash automation

### Phase 4 — Application Deployment

- [ ] Backend application deployment
- [ ] PostgreSQL database administration
- [ ] Reverse proxy configuration
- [ ] Application service management

### Future Phases

- [ ] Containerization with Docker
- [ ] CI/CD pipelines
- [ ] Configuration management with Ansible
- [ ] Monitoring and observability
- [ ] Infrastructure as Code with Terraform
- [ ] Container orchestration with Kubernetes
- [ ] Cloud infrastructure

## Engineering Principles

- Automate repetitive infrastructure tasks.
- Validate configurations before deployment.
- Preserve existing resources whenever possible.
- Apply least privilege and defense in depth.
- Test and document infrastructure changes.
- Distinguish verified behavior from untested assumptions.
- Document failures, limitations and troubleshooting procedures.

## Project Status

**In active development.**

The infrastructure, networking and security foundations are operational. End-to-end automated provisioning in a clean environment has not yet been tested.

The next phase focuses on advanced Linux system administration before application deployment.

## License

This project is distributed under the [MIT License](LICENSE).
