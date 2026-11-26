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
