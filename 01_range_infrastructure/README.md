# Day 1: Automated Cyber Range Infrastructure

## Objective

Build a fully automated, multi-segmented network security lab using Docker Compose. The range creates separate attacker, IoT/victim, and monitoring networks connected by a Linux gateway router.

This lab proves practical understanding of:

- Network segmentation.
- Static routing between isolated subnets.
- Linux packet forwarding.
- Gateway-based traffic mirroring.
- Repeatable infrastructure as code.

## Architecture

```text
              Attacker Network
              10.10.10.0/24
                    |
                    |
             10.10.10.254
          gateway-router
             10.20.20.254
                    |
        +-----------+-----------+
        |                       |
   IoT/Victim Network      Monitor Network
    10.20.20.0/24          10.30.30.0/24
        |                       |
  iot-device               monitor-ids
  10.20.20.20              10.30.30.30
```

## Components

| Component | IP Address | Purpose |
| --- | --- | --- |
| `attacker-node` | `10.10.10.10` | Offensive testing node with network tools |
| `gateway-router` | `10.10.10.254`, `10.20.20.254`, `10.30.30.254` | Routes traffic and mirrors IoT packets |
| `iot-device` | `10.20.20.20` | Simulated IoT/victim HTTP service |
| `monitor-ids` | `10.30.30.30` | Forensics node for packet capture |

## Engineering Highlights

- Uses Docker Compose as infrastructure as code.
- Uses the `nicolaka/netshoot` image so common network tools are already available.
- Enables kernel-level IPv4 forwarding inside the gateway container.
- Adds static routes on endpoint containers so traffic crosses the custom gateway instead of Docker's default bridge gateway.
- Mirrors traffic touching the IoT interface to the monitoring node using the iptables `TEE` target.
- Detects the IoT-facing gateway interface dynamically, avoiding fragile hard-coded interface names such as `eth1`.

## Files

```text
01_range_infrastructure/
├── README.md
├── docker-compose.yml
└── scripts/
    ├── setup_routing.sh
    └── verify_connectivity.sh
```

## Usage

Start the lab:

```bash
docker compose up -d
```

Verify the containers:

```bash
docker ps
```

Run the verification script:

```bash
./scripts/verify_connectivity.sh
```

Manually test from the attacker node:

```bash
docker exec -it attacker-node sh
ping -c 4 10.20.20.20
curl http://10.20.20.20
```

Capture mirrored traffic from the monitor node:

```bash
docker exec -it monitor-ids tcpdump -ni any host 10.20.20.20
```

In a second terminal, generate traffic:

```bash
docker exec -it attacker-node ping -c 4 10.20.20.20
docker exec -it attacker-node curl http://10.20.20.20
```

Stop the lab:

```bash
docker compose down
```

## Troubleshooting Notes

Initial pings can fail even when all containers are running if the endpoint containers do not know where the remote subnet is. The fix is to add static routes:

- `attacker-node` sends `10.20.20.0/24` through `10.10.10.254`.
- `iot-device` sends `10.10.10.0/24` through `10.20.20.254`.

Another common failure is accidentally creating a directory named like a script, for example `gateway-setup.sh/`. The corrected layout keeps scripts inside `01_range_infrastructure/scripts/` as normal files.

If traffic forwarding works but mirroring does not appear in `tcpdump`, check whether the host kernel supports the iptables `TEE` target:

```bash
docker exec -it gateway-router iptables -t mangle -S
docker exec -it gateway-router ip -4 addr
```

## Proof Checklist

- `docker compose up -d` starts all four containers.
- `attacker-node` can ping `iot-device`.
- `attacker-node` can access the IoT HTTP service.
- `monitor-ids` can observe mirrored traffic with `tcpdump`.
- Routing and mirroring configuration is stored in code, not manual terminal history.
