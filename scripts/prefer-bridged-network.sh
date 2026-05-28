#!/usr/bin/env bash
set -euxo pipefail

echo "=== prefer-bridged-network.sh: prefer bridged adapter for outbound traffic ==="

# Ensure script is run as root
if [ "${EUID}" -ne 0 ]; then
  echo "This script must be run as root."
  echo "Example:"
  echo "  sudo ~/prefer-bridged-network.sh"
  exit 1
fi

NAT_IP_PREFIX="10.0.2."
HOST_ONLY_PREFIX="192.168.56."

NAT_METRIC="500"
BRIDGED_METRIC="100"

# Find interfaces by IP pattern
NAT_IFACE="$(ip -o -4 addr show | awk -v prefix="$NAT_IP_PREFIX" '$4 ~ prefix {print $2; exit}')"
HOST_ONLY_IFACE="$(ip -o -4 addr show | awk -v prefix="$HOST_ONLY_PREFIX" '$4 ~ prefix {print $2; exit}')"

# Find bridged interface by excluding NAT and host-only
BRIDGED_IFACE="$(ip -o -4 addr show | awk -v nat="$NAT_IFACE" -v hostonly="$HOST_ONLY_IFACE" '$2 != nat && $2 != hostonly && $4 !~ /^127/ {print $2; exit}')"

if [ -z "${NAT_IFACE}" ]; then
  echo "Could not detect NAT interface. Expected IP starting with ${NAT_IP_PREFIX}"
  exit 1
fi

if [ -z "${BRIDGED_IFACE}" ]; then
  echo "Could not detect bridged interface."
  exit 1
fi

echo "Detected NAT interface: ${NAT_IFACE}"
echo "Detected host-only interface: ${HOST_ONLY_IFACE:-not found}"
echo "Detected bridged interface: ${BRIDGED_IFACE}"

NAT_CONN="$(nmcli -t -f NAME,DEVICE connection show --active | awk -F: -v dev="$NAT_IFACE" '$2 == dev {print $1; exit}')"
BRIDGED_CONN="$(nmcli -t -f NAME,DEVICE connection show --active | awk -F: -v dev="$BRIDGED_IFACE" '$2 == dev {print $1; exit}')"

if [ -z "${NAT_CONN}" ]; then
  echo "Could not find active NetworkManager connection for ${NAT_IFACE}"
  exit 1
fi

if [ -z "${BRIDGED_CONN}" ]; then
  echo "Could not find active NetworkManager connection for ${BRIDGED_IFACE}"
  exit 1
fi

echo "NAT connection: ${NAT_CONN}"
echo "Bridged connection: ${BRIDGED_CONN}"

nmcli connection modify "${NAT_CONN}" ipv4.route-metric "${NAT_METRIC}"
nmcli connection modify "${BRIDGED_CONN}" ipv4.route-metric "${BRIDGED_METRIC}"

nmcli connection down "${NAT_CONN}" || true
nmcli connection up "${NAT_CONN}"

nmcli connection down "${BRIDGED_CONN}" || true
nmcli connection up "${BRIDGED_CONN}"

echo "Current routes:"
ip route

echo "=== Bridged network preference applied ==="