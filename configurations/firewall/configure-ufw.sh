#!/bin/bash

set -euo pipefail

# Configuration

LAN_SUBNET="192.168.1.0/24"
SSH_PORT=22
MDNS_PORT=5353
MDNS_ADDRESS="224.0.0.251"

# Prerequisites validation

# Check root privileges

if [[ $EUID -ne 0 ]]; then
   echo "This script must be run as root"
   exit 1
fi

# Check UFW availability

if ! command -v ufw &> /dev/null; then
    echo "UFW is not available"
    exit 1
fi

# Check IPv6 firewall support

if ! grep -qx 'IPV6=yes' /etc/default/ufw; then
    echo "IPv6 firewall support is not enabled" >&2
    exit 1
fi

# Configure default policies
ufw default deny routed 
ufw default deny incoming 
ufw default allow outgoing

# Allow SSH
ufw allow from "$LAN_SUBNET" to any port "$SSH_PORT" proto tcp

# Allow mDNS

ufw allow from "$LAN_SUBNET" to "$MDNS_ADDRESS" port "$MDNS_PORT" proto udp

# Enable firewall

ufw --force enable

# Display firewall status

ufw status verbose
