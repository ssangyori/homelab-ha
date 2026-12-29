#!/bin/bash

set -euo pipefail

if [ "$EUID" -ne 0 ]; then
    echo "ERROR: Run this script with sudo"
    exit 1
fi

if [ "$#" -ne 2 ]; then
    echo "Usage: $0 <hostname> <IP>"
    exit 1
fi

HOSTNAME_NEW="$1"
IP_NEW="$2"

SOURCE_MAC="${SOURCE_MAC:?ERROR: Set the original server MAC address}"
SOURCE_MAC="${SOURCE_MAC,,}"
CURRENT_MAC=$(cat /sys/class/net/ens160/address)

if [ "$CURRENT_MAC" = "$SOURCE_MAC" ]; then
    echo "ERROR: Original server detected"
    exit 1
fi

case "$HOSTNAME_NEW:$IP_NEW" in
    web-02:192.168.35.32) ;;
    db-02:192.168.35.42) ;;
    mon-02:192.168.35.52) ;;
    dns-02:192.168.35.82) ;;
    *)
        echo "ERROR: Invalid hostname or IP"
        exit 1
        ;;
esac

if [ "$(cat /sys/class/net/ens160/carrier)" != "0" ]; then
    echo "ERROR: Disconnect the network first"
    exit 1
fi

echo "Server initialization start"
echo "Hostname: $HOSTNAME_NEW"
echo "IP Address: $IP_NEW"

echo "[1/4] Changing hostname"

hostnamectl set-hostname "${HOSTNAME_NEW}.homelab.home.arpa"

echo "Hostname configuration completed"

echo "[2/4] Regenerating machine ID"

truncate -s 0 /etc/machine-id
rm -f /var/lib/dbus/machine-id
systemd-machine-id-setup

echo "Machine ID configuration completed"
cat /etc/machine-id

echo "[3/4] Regenerating SSH host keys"

rm -f /etc/ssh/ssh_host_*
ssh-keygen -A
sshd -t

echo "SSH host key configuration completed"
ls -l /etc/ssh/ssh_host_*

echo "[4/4] Configuring network"

nmcli con mod ens160 ipv4.addresses "${IP_NEW}/24"
nmcli con mod ens160 ipv4.gateway 192.168.35.1
nmcli con mod ens160 ipv4.dns "210.220.163.82 219.250.36.130"
nmcli con mod ens160 ipv4.method manual
nmcli con mod ens160 connection.autoconnect yes

echo "Network configuration completed"

nmcli con show ens160 | grep ipv4

echo "Server initialization completed"
echo "Reboot required"
hostname
