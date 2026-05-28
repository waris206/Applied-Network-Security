#!/bin/sh
set -eu

ATTACKER_NET="10.10.10.0/24"
IOT_NET="10.20.20.0/24"
MONITOR_NODE="10.30.30.30"

echo "[gateway] Enabling IPv4 forwarding"
sysctl -w net.ipv4.ip_forward=1

echo "[gateway] Detecting IoT-facing interface"
IOT_IFACE="$(ip -o -4 addr show | awk '$4 == "10.20.20.254/24" { print $2; exit }')"

if [ -z "$IOT_IFACE" ]; then
  echo "[gateway] Could not find interface for 10.20.20.254/24" >&2
  ip -4 addr >&2
  exit 1
fi

echo "[gateway] IoT interface: $IOT_IFACE"

echo "[gateway] Resetting lab forwarding and mirror rules"
iptables -F FORWARD
iptables -t mangle -F PREROUTING
iptables -t mangle -F POSTROUTING

echo "[gateway] Allowing routed traffic between attacker and IoT networks"
iptables -A FORWARD -s "$ATTACKER_NET" -d "$IOT_NET" -j ACCEPT
iptables -A FORWARD -s "$IOT_NET" -d "$ATTACKER_NET" -j ACCEPT

echo "[gateway] Mirroring IoT ingress and egress traffic to monitor node"
iptables -t mangle -A PREROUTING -i "$IOT_IFACE" -j TEE --gateway "$MONITOR_NODE"
iptables -t mangle -A POSTROUTING -o "$IOT_IFACE" -j TEE --gateway "$MONITOR_NODE"

echo "[gateway] Routing setup complete"
