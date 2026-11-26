**English** | [Français](../../fr/infrastructure/hyperv-provisioning.md)

# Hyper-V Infrastructure Provisioning

## Objective

Automate the provisioning of a Linux virtual machine and its virtual network infrastructure using PowerShell and Microsoft Hyper-V.

## Environment

- Windows host with Hyper-V enabled.
- WSL 2 as the administration workstation.
- Ubuntu Server 24.04 LTS installation image.
- PowerShell.
- Physical Ethernet network adapter.

## Infrastructure Architecture

Infrastructure provisioning is divided into two independent PowerShell scripts.

| Script | Responsibility |
|---|---|
| New-LabSwitch.ps1 | External virtual switch provisioning |
| New-LabVM.ps1 | Virtual machine provisioning |

Separating these responsibilities allows each infrastructure component to be maintained and validated independently.

## Virtual Switch Configuration

| Resource | Configuration |
|---|---|
| Switch name | DevOps-External |
| Switch type | External |
| Physical adapter | Ethernet |
| Management OS access | Enabled |
| Local subnet | 192.168.1.0/24 |
| IP address allocation | DHCP |

The external virtual switch replaced the Hyper-V Default Switch following a connectivity issue between WSL 2 and the virtual machine.

See [WSL and Hyper-V connectivity troubleshooting](../troubleshooting/wsl-hyperv-connectivity.md) for additional information.

## Virtual Machine Configuration

| Resource | Configuration |
|---|---|
| VM name | devops-server-01 |
| Generation | 2 |
| CPU | 4 vCPU |
| Startup memory | 4 GiB |
| Virtual disk | 80 GiB, dynamically allocated |
| Network | DevOps-External |
| Secure Boot | Enabled |
| Secure Boot template | MicrosoftUEFICertificateAuthority |

## Virtual Switch Provisioning

Script: [New-LabSwitch.ps1](../../../infrastructure/hyperv/New-LabSwitch.ps1)

The script performs the following operations:

1. Retrieves the physical network adapter.
2. Checks whether the virtual switch already exists.
3. Validates the physical adapter availability.
4. Validates the configuration of an existing switch.
5. Creates the external virtual switch if required.
6. Handles provisioning errors.

### Idempotent Behavior

| Initial state | Behavior |
|---|---|
| Physical adapter unavailable | Raises an exception |
| Virtual switch absent | Creates the switch |
| Existing switch with matching configuration | Returns successfully without modification |
| Existing switch with incorrect configuration | Raises an exception |

The script does not automatically replace or modify an incorrectly configured existing switch.

## Virtual Machine Provisioning

Script: [New-LabVM.ps1](../../../infrastructure/hyperv/New-LabVM.ps1)

The script performs the following operations:

1. Validates infrastructure prerequisites.
2. Creates the storage directory if required.
3. Creates the virtual machine and its virtual disk.
4. Configures virtual processors.
5. Attaches the Ubuntu installation ISO.
6. Configures UEFI Secure Boot.
7. Configures the boot order.
8. Starts the virtual machine.

## Safety and Error Handling

The provisioning scripts implement:

- Physical network adapter validation.
- Virtual switch availability and configuration validation.
- ISO availability validation.
- Storage directory validation.
- Duplicate virtual machine detection.
- Existing virtual disk protection.
- Exception handling using try/catch.
- Fail-fast behavior using ErrorActionPreference.

Existing resources are not automatically deleted or replaced.

## Execution

Run the scripts from an elevated PowerShell session on the Windows host, using the following order:

1. New-LabSwitch.ps1
2. New-LabVM.ps1

From the repository root:

```powershell
.\infrastructure\hyperv\New-LabSwitch.ps1
.\infrastructure\hyperv\New-LabVM.ps1
```

The virtual machine provisioning script is intended for initial deployment and will reject an existing virtual machine with the same name.

Creating an external virtual switch may temporarily interrupt host network connectivity.

## Validation Results

Tested on November 26, 2026.

### Virtual Switch Provisioning

| Test | Result |
|---|---|
| External switch configuration validation | Passed |
| Physical adapter association validation | Passed |
| Management OS access validation | Passed |
| Existing switch detection | Passed |
| Two consecutive executions | Passed |
| Existing switch preservation | Passed |
| SSH connectivity after execution | Passed |
| New switch creation using the script | Not tested |
| Incorrect switch configuration detection | Not tested |
| Missing physical adapter detection | Not tested |

The external switch was initially created manually. The automation script was subsequently validated against the existing configuration.

### Virtual Machine Provisioning

| Test | Result |
|---|---|
| PowerShell syntax validation | Passed |
| VM provisioning | Passed |
| CPU configuration | Passed |
| Startup memory configuration | Passed |
| Dynamic virtual disk configuration | Passed |
| ISO attachment | Passed |
| Secure Boot configuration | Passed |
| Boot order configuration | Passed |
| Initial network adapter configuration | Passed |
| Duplicate VM protection | Passed |
| Existing VM preservation | Passed |
| Full provisioning using the external switch | Not tested |

The initial VM provisioning tests were performed using the Default Switch. The virtual machine was subsequently migrated to the dedicated external switch.

## Current Limitations

- Configuration values are currently hardcoded.
- Ubuntu installation is manual.
- Automatic rollback is not implemented.
- Virtual machine provisioning is not fully idempotent.
- Virtual switch provisioning does not reconcile incorrect existing configurations.
- Post-deployment validation is performed manually.
- Not all prerequisite failure scenarios have been tested.
- End-to-end provisioning on a clean environment using both scripts has not yet been tested.

## Future Improvements

- Parameterized provisioning.
- Automated post-deployment validation.
- Improved error handling and rollback.
- Idempotent virtual machine provisioning.
- Automated infrastructure testing.
- Automated Ubuntu installation using Autoinstall and cloud-init.
- Configuration management using Ansible.

## Related Documentation

- [Ubuntu Server installation](../linux/ubuntu-server-installation.md)
- [WSL and Hyper-V connectivity troubleshooting](../troubleshooting/wsl-hyperv-connectivity.md)
- [mDNS configuration](../networking/mdns-configuration.md)
- [SSH hardening and firewall configuration](../security/ssh-hardening.md)