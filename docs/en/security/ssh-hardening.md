**English** | [Français](../../fr/security/ssh-hardening.md)

# SSH Hardening and Firewall Configuration

## Objective

Secure remote administration of the Ubuntu Server virtual machine by enforcing SSH key-based authentication and restricting incoming network traffic.

## Security Strategy

The server implements multiple layers of security:

- Dedicated non-root administration account.
- ED25519 SSH key-based authentication.
- Passphrase-protected private key.
- Disabled SSH password authentication.
- Disabled remote root login.
- Restricted incoming network traffic.
- IPv6 firewall support.
- System package updates.

## SSH Key Generation

A dedicated SSH key pair was generated on the WSL 2 administration environment:

```bash
ssh-keygen -t ed25519 -f ~/.ssh/id_ed25519_homelab
```

The private key was protected with a passphrase.

The public key was transferred to the server before disabling password authentication:

```bash
ssh-copy-id -i ~/.ssh/id_ed25519_homelab.pub \
    devops@192.168.1.49
```

The private key remains on the administration workstation and must never be committed to the repository.

## SSH Server Hardening

A dedicated configuration file was created:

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

The configuration is version-controlled in the repository:

[00-hardening.conf](../../../configurations/ssh/00-hardening.conf)

### Configuration Explanation

| Directive | Purpose |
|---|---|
| PermitRootLogin no | Disable direct remote root login |
| PasswordAuthentication no | Disable password-based authentication |
| PubkeyAuthentication yes | Enable public key authentication |
| KbdInteractiveAuthentication no | Disable keyboard-interactive authentication |
| PermitEmptyPasswords no | Reject empty passwords |
| MaxAuthTries 3 | Limit authentication attempts per connection |
| X11Forwarding no | Disable unnecessary X11 forwarding |

### Configuration Precedence

The existing cloud-init configuration contained a directive enabling password authentication.

The `00-hardening.conf` filename was selected to ensure that its directives were processed before those in `50-cloud-init.conf`.

The effective SSH configuration was inspected to confirm that the intended security settings were applied.

## SSH Configuration Validation

Validate the configuration syntax before reloading the service:

```bash
sudo sshd -t
```

Inspect the effective configuration:

```bash
sudo sshd -T
```

Reload the SSH service:

```bash
sudo systemctl reload ssh
```

An existing SSH session was kept open while establishing a new connection to reduce the risk of losing remote access.

### Authentication Tests

Verify that public key authentication works:

```bash
ssh devops-server-01
```

Verify that password authentication is rejected:

```bash
ssh -o PubkeyAuthentication=no \
    -o PreferredAuthentications=password \
    devops-server-01
```

Expected result:

```text
Permission denied (publickey).
```

Both tests were successful.

## Firewall Configuration

UFW was configured to restrict incoming network traffic.

### Default Policies

```bash
sudo ufw default deny incoming
sudo ufw default allow outgoing
sudo ufw default deny routed
```

### Authorized Traffic

| Source | Destination | Protocol | Port |
|---|---|---|---|
| 192.168.1.0/24 | Any local address | TCP | 22 |
| 192.168.1.0/24 | 224.0.0.251 | UDP | 5353 |

The SSH rule restricts remote administration to the authorized IPv4 subnet.

The mDNS rule explicitly permits local multicast hostname resolution.

```bash
sudo ufw allow from 192.168.1.0/24 \
    to any port 22 proto tcp

sudo ufw allow from 192.168.1.0/24 \
    to 224.0.0.251 port 5353 proto udp
```

IPv6 firewall support was verified in `/etc/default/ufw`.

The firewall was enabled and configured to start automatically during system boot.

## Firewall Automation

The manual firewall configuration procedure was automated using Bash.

Script: [configure-ufw.sh](../../../configurations/firewall/configure-ufw.sh)

The script implements:

- Strict Bash error handling.
- Root privilege validation.
- UFW availability validation.
- IPv6 firewall configuration validation.
- Centralized configuration variables.
- Default firewall policy configuration.
- Restricted SSH and mDNS rules.
- Automatic firewall activation.
- Firewall status reporting.

### Execution

Transfer the script to the server:

```bash
scp configurations/firewall/configure-ufw.sh \
    devops-server-01:~/
```

Execute it on the Ubuntu Server:

```bash
sudo bash ~/configure-ufw.sh
```

### Idempotence Validation

The script was executed twice consecutively against the existing firewall configuration.

UFW detected the existing rules and returned:

```text
Skipping adding existing rule
```

The firewall retained the same two explicit user-defined rules after both executions.

SSH connectivity and mDNS hostname resolution remained operational.

## Validation Results

Validated on November 26, 2026.

| Test | Result |
|---|---|
| SSH configuration syntax | Passed |
| Effective SSH configuration | Passed |
| Public key authentication | Passed |
| Password authentication rejection | Passed |
| Direct root login disabled in configuration | Verified |
| Bash script syntax | Passed |
| Firewall script execution | Passed |
| Repeated execution without duplicate rules | Passed |
| Firewall enabled at startup | Verified |
| SSH connectivity after firewall configuration | Passed |
| mDNS resolution after firewall configuration | Passed |
| Unauthorized network access rejection | Not tested |
| Independent IPv6 filtering test | Not tested |
| Firewall automation on a clean server | Not tested |

## Current Limitations

- Firewall automation preserves existing rules and does not remove unauthorized pre-existing rules.
- Repeated execution ensures no duplication of identical rules, but does not guarantee complete configuration convergence.
- Firewall settings are currently specific to the homelab network.
- The SSH server configuration is deployed manually.
- Firewall filtering from an unauthorized network has not been independently tested.
- Built-in UFW rules are not managed by the automation script.

## Future Improvements

- Automated SSH configuration deployment.
- Parameterized firewall configuration.
- Configuration management using Ansible.
- Automated security validation.
- Centralized authentication log monitoring.
- SSH brute-force detection and intrusion prevention.

## Related Documentation

- [Ubuntu Server installation](../linux/ubuntu-server-installation.md)
- [WSL and Hyper-V connectivity troubleshooting](../troubleshooting/wsl-hyperv-connectivity.md)
- [mDNS configuration](../networking/mdns-configuration.md)
