**English** | [Français](../../fr/infrastructure/hyperv-provisioning.md)

# Hyper-V Virtual Machine Provisioning

## Objective

Automate the provisioning of a Linux virtual machine using PowerShell and Microsoft Hyper-V.

## Environment

- Windows host with Hyper-V enabled
- WSL 2 as the administration workstation
- Ubuntu Server 24.04 LTS installation image
- PowerShell

## Virtual Machine Configuration

| Resource | Configuration |
|---|---|
| VM name | devops-server-01 |
| Generation | 2 |
| CPU | 4 vCPU |
| Startup memory | 4 GiB |
| Virtual disk | 80 GiB, dynamically allocated |
| Network | Default Switch |
| Secure Boot | Enabled |
| Secure Boot template | MicrosoftUEFICertificateAuthority |

## Implementation

The provisioning script is located at `infrastructure/hyperv/New-LabVM.ps1`.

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

The script includes:

- ISO availability validation.
- Storage directory validation.
- Duplicate virtual machine detection.
- Virtual switch validation.
- Existing virtual disk protection.
- Exception handling using try/catch.
- Fail-fast behavior using ErrorActionPreference.

## Execution

Run the PowerShell script with administrator privileges on the Windows host.

## Validation Results

Tested on November 26, 2026.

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
| Network adapter configuration | Passed |
| Duplicate VM protection | Passed |
| Existing VM preservation | Passed |

## Current Limitations

- Configuration values are currently hardcoded.
- Ubuntu installation is manual.
- Automatic rollback is not implemented.
- Full idempotency is not implemented.
- Post-deployment validation is performed manually.
- Not all prerequisite failure scenarios have been tested.

## Future Improvements

- Parameterized provisioning.
- Automated post-deployment validation.
- Improved error handling and rollback.
- Idempotent execution.
- Automated Ubuntu installation using Autoinstall and cloud-init.