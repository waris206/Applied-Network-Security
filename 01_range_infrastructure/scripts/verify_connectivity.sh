#!/bin/sh
set -eu

echo "[verify] Containers"
docker ps --filter "name=gateway-router" \
  --filter "name=attacker-node" \
  --filter "name=iot-device" \
  --filter "name=monitor-ids" \
  --format "table {{.Names}}\t{{.Status}}"

echo
echo "[verify] Attacker route table"
docker exec attacker-node ip route

echo
echo "[verify] IoT route table"
docker exec iot-device ip route

echo
echo "[verify] Gateway forwarding rules"
docker exec gateway-router iptables -S FORWARD

echo
echo "[verify] Gateway mirror rules"
docker exec gateway-router iptables -t mangle -S

echo
echo "[verify] Ping attacker -> IoT"
docker exec attacker-node ping -c 4 10.20.20.20

echo
echo "[verify] HTTP attacker -> IoT"
docker exec attacker-node curl -I --max-time 5 http://10.20.20.20
