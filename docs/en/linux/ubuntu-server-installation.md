**English** | [Français](../../fr/linux/ubuntu-server-installation.md)

# Ubuntu Server Installation

## Objective

Deploy an Ubuntu Server virtual machine as the foundation of the DevOps homelab infrastructure.

The server is designed to host future applications, automation tools, containerized services and monitoring solutions.

## Environment

| Component | Configuration |
|---|---|
| Hypervisor | Microsoft Hyper-V |
| Operating system | Ubuntu Server 24.04.5 LTS |
| Architecture | x86_64 |
| Virtual processors | 4 vCPU |
| Startup memory | 4 GiB |
| Virtual disk | 80 GiB, dynamically allocated |
| Hostname | devops-server-01 |
| Administration workstation | WSL 2 |

## Installation Choices

- Standard Ubuntu Server installation.
- No graphical desktop environment.
- DHCP-based network configuration.
- OpenSSH server installed during system installation.
- Dedicated non-root administration account.
- No additional server snaps selected.

Starting with a minimal set of services allows infrastructure components to be installed and configured progressively according to project requirements.

## Initial System Configuration

After installation, the server was accessed remotely using SSH.

The initial configuration included:

- Verification of network interfaces and routing.
- Configuration of SSH key-based authentication.
- SSH security hardening.
- Configuration of the UFW firewall.
- System package updates.
- Local hostname resolution using mDNS.

## Package Management

The system package index was refreshed and available updates were installed using:

```bash
sudo apt update
apt list --upgradable
sudo apt upgrade
```

The reboot requirement was checked using:

```bash
if [ -f /var/run/reboot-required ]; then
    cat /var/run/reboot-required
else
    echo "No reboot required"
fi
```

No reboot was required following the initial update procedure.

## Validation Results

Validated on November 26, 2026.

| Test | Result |
|---|---|
| Operating system installation | Passed |
| Successful system boot | Passed |
| Network connectivity | Passed |
| DHCP address allocation | Passed |
| Remote SSH administration | Passed |
| System package updates | Passed |

## Related Documentation

- [Hyper-V provisioning](../infrastructure/hyperv-provisioning.md)
- [WSL and Hyper-V connectivity troubleshooting](../troubleshooting/wsl-hyperv-connectivity.md)
- [mDNS configuration](../networking/mdns-configuration.md)
- [SSH hardening and firewall configuration](../security/ssh-hardening.md)

## Current Limitations

- Operating system installation is currently manual.
- Initial system configuration is partially automated.
- Automated storage configuration is not yet implemented.

## Future Improvements

- Automated installation using Ubuntu Autoinstall.
- Initial system configuration using cloud-init.
- Configuration management using Ansible.
- Automated post-installation validation.