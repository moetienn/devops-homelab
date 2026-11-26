**English** | [Français](../../fr/troubleshooting/wsl-hyperv-connectivity.md)

# WSL 2 and Hyper-V Connectivity Troubleshooting

## Context

The DevOps homelab uses Windows with Hyper-V as its virtualization platform and WSL 2 as its administration environment.

The objective was to establish SSH connectivity from WSL 2 to an Ubuntu Server virtual machine.

## Initial Problem

The Ubuntu Server virtual machine was connected to the Hyper-V Default Switch.

Windows could successfully communicate with the virtual machine, but connections originating from WSL 2 failed.

| Component | Initial IPv4 address |
|---|---|
| Ubuntu Server VM | 172.19.42.122/20 |
| WSL 2 | 172.21.183.246/20 |

## Initial Diagnostics

The following tools were used to investigate the connectivity issue:

- `ip addr`: inspect network interfaces and IP addresses.
- `ip route`: inspect routing tables.
- `ping`: test ICMP connectivity.
- `Test-NetConnection`: test TCP connectivity from Windows.
- `ssh`: test remote administration.

### Diagnostic Results

| Source | Destination | Protocol | Result |
|---|---|---|---|
| Windows | Ubuntu Server | ICMP | Success |
| Windows | Ubuntu Server | TCP 22 | Success |
| WSL 2 | Ubuntu Server | ICMP | Timeout |
| WSL 2 | Ubuntu Server | TCP 22 | Timeout |

These results indicated that the SSH service was reachable from Windows and that the connectivity issue was specific to the network path between WSL 2 and the virtual machine.

WSL 2 and the Hyper-V Default Switch were using separate virtual network segments.

## First Attempt: WSL Mirrored Networking

WSL 2 was reconfigured to use mirrored networking instead of its default NAT networking mode.

The following configuration was added to the Windows `.wslconfig` file:

```ini
[wsl2]
networkingMode=mirrored
```

WSL was restarted using PowerShell:

```powershell
wsl --shutdown
```

After restarting WSL, its network interface was associated with the physical local network.

However, connectivity to the virtual machine through the Hyper-V Default Switch remained unavailable.

This change alone did not resolve the issue.

## Final Solution: External Hyper-V Virtual Switch

A dedicated external virtual switch was created and associated with the physical Ethernet adapter.

From an elevated PowerShell session:

```powershell
New-VMSwitch `
    -Name "DevOps-External" `
    -NetAdapterName "Ethernet" `
    -AllowManagementOS $true
```

The virtual machine was then connected to the new switch:

```powershell
Connect-VMNetworkAdapter `
    -VMName "devops-server-01" `
    -SwitchName "DevOps-External"
```

The virtual machine obtained an IPv4 address from the local network DHCP server.

## Final Network Configuration

| Component | Configuration |
|---|---|
| WSL 2 networking mode | Mirrored |
| Hyper-V switch | DevOps-External |
| Switch type | External |
| Physical adapter | Ethernet |
| Management OS access | Enabled |
| Local subnet | 192.168.1.0/24 |
| WSL 2 observed IPv4 | 192.168.1.23 |
| Ubuntu Server observed IPv4 | 192.168.1.49 |
| VM address allocation | DHCP |

The listed IP addresses reflect the observed configuration and may change through DHCP.

## Validation

Connectivity was successfully restored.

| Test | Result |
|---|---|
| VM obtains a LAN IPv4 address | Passed |
| SSH connectivity from WSL 2 | Passed |
| Remote server administration | Passed |
| Subsequent SSH connections | Passed |

## Infrastructure Automation

Following the successful resolution, the external switch provisioning procedure was automated using PowerShell.

Script: [New-LabSwitch.ps1](../../../infrastructure/hyperv/New-LabSwitch.ps1)

The script implements:

- Physical network adapter validation.
- Existing virtual switch detection.
- Existing switch configuration validation.
- External switch provisioning.
- Error handling.
- Safe repeated execution when the existing configuration matches expectations.

The existing-switch scenario was successfully tested through two consecutive executions.

Creating a new switch using the script was not tested, as removing the currently operating switch could disrupt network connectivity.

## Lessons Learned

- Successful connectivity from one environment does not guarantee connectivity from another.
- Virtual switches and NAT boundaries must be considered when troubleshooting virtualized infrastructure.
- Testing ICMP and TCP independently helps narrow down connectivity problems.
- Infrastructure changes should be validated before being automated.
- Automation should avoid unnecessary modifications to existing resources.

## Current Limitations

- The virtual machine relies on DHCP.
- Router administration is unavailable.
- The precise underlying packet filtering or forwarding mechanism responsible for the original failure was not independently isolated.
- The external switch configuration exposes the virtual machine directly to the local network, requiring appropriate host-level security controls.

## Related Documentation

- [Hyper-V provisioning](../infrastructure/hyperv-provisioning.md)
- [Ubuntu Server installation](../linux/ubuntu-server-installation.md)
- [mDNS configuration](../networking/mdns-configuration.md)
- [SSH hardening and firewall configuration](../security/ssh-hardening.md)