**English** | [Français](../../fr/networking/mdns-configuration.md)

# Local Hostname Resolution with mDNS

## Objective

Provide reliable hostname-based access to the Ubuntu Server virtual machine without relying on a static IP address or router configuration.

## Initial Problem

The Ubuntu Server virtual machine receives its IPv4 address dynamically through DHCP.

Although SSH connectivity was successfully established, connecting directly to an IP address introduced a dependency on the current DHCP lease.

Two alternative solutions were considered:

- Configuring a static IP address.
- Configuring a DHCP reservation on the router.

Router administration was unavailable, and the DHCP allocation range could not be verified. Assigning a static IP address could therefore introduce an address conflict.

An attempt to resolve `devops-server-01.home` through conventional DNS also failed with an NXDOMAIN response.

Multicast DNS (mDNS) was selected as an alternative solution.

## Technical Environment

| Component | Configuration |
|---|---|
| Server | Ubuntu Server 24.04 LTS |
| Administration client | Ubuntu on WSL 2 |
| Hostname | devops-server-01 |
| mDNS hostname | devops-server-01.local |
| Local subnet | 192.168.1.0/24 |
| IPv4 multicast address | 224.0.0.251 |
| Protocol | UDP |
| Port | 5353 |
| mDNS implementation | Avahi |

## Server Configuration

Install Avahi on Ubuntu Server:

```bash
sudo apt install avahi-daemon
```

Verify the service:

```bash
systemctl status avahi-daemon
```

Avahi advertises the server hostname on the local network using mDNS.

### Firewall Configuration

An explicit firewall rule was added to allow IPv4 mDNS traffic from the local subnet:

```bash
sudo ufw allow from 192.168.1.0/24 \
    to 224.0.0.251 port 5353 proto udp
```

This rule is also included in the automated firewall configuration script.

Script: [configure-ufw.sh](../../../configurations/firewall/configure-ufw.sh)

## Client Configuration

Install the required packages on the WSL 2 administration environment:

```bash
sudo apt install libnss-mdns avahi-daemon avahi-utils
```

The packages provide:

- `avahi-daemon`: mDNS service.
- `libnss-mdns`: integration with the Linux name resolution mechanism.
- `avahi-utils`: diagnostic utilities.

## Hostname Resolution

Verify hostname resolution using the system resolver:

```bash
getent ahostsv4 devops-server-01.local
```

Alternatively, query Avahi directly:

```bash
avahi-resolve-host-name -4 devops-server-01.local
```

Both methods successfully resolved the server hostname to its current IPv4 address.

## SSH Client Configuration

A dedicated SSH client configuration was created in `~/.ssh/config`:

```sshconfig
Host devops-server-01
    HostName devops-server-01.local
    User devops
    Port 22
    AddressFamily inet
    IdentityFile ~/.ssh/id_ed25519_homelab
    IdentitiesOnly yes
```

The server can now be accessed using:

```bash
ssh devops-server-01
```

The SSH client resolves the hostname before establishing the connection.

IPv4 is explicitly selected to match the current SSH firewall policy.

## Validation Results

| Test | Result |
|---|---|
| Avahi hostname resolution | Passed |
| System hostname resolution | Passed |
| SSH connection using the mDNS hostname | Passed |
| SSH connection using the configured alias | Passed |
| Connectivity after firewall automation | Passed |
| Resolution following an actual DHCP address change | Not tested |

## Benefits

- No dependency on a manually configured static IP address.
- No router configuration required.
- Simplified remote administration.
- Compatibility with dynamic IPv4 address allocation.
- Human-readable server identification.

## Current Limitations

- mDNS is primarily intended for local-link communication.
- Multicast traffic must be supported by the network.
- The current implementation is validated on a single local subnet using IPv4.
- Hostname resolution after an actual DHCP address change has not yet been tested.
- mDNS is not an authenticated naming mechanism and does not replace SSH host key verification.

## Future Improvements

- Centralized DNS infrastructure for larger deployments.
- Automated hostname resolution validation.
- Configuration management using Ansible.

## Related Documentation

- [Ubuntu Server installation](../linux/ubuntu-server-installation.md)
- [WSL and Hyper-V connectivity troubleshooting](../troubleshooting/wsl-hyperv-connectivity.md)
- [SSH hardening and firewall configuration](../security/ssh-hardening.md)
