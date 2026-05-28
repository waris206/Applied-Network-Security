# Applied Network Security

This repository documents a hands-on network security portfolio built through daily, real-world lab tasks. Each lab is designed to prove one focused skill: network design, traffic analysis, attack simulation, detection engineering, forensics, or infrastructure automation.

The goal is not only to run tools, but to engineer repeatable security environments that can be explained, tested, and improved.

## Lab Index

| Day | Lab | Focus | Status |
| --- | --- | --- | --- |
| 01 | [Automated Cyber Range Infrastructure](01_range_infrastructure/) | Docker networking, routing, segmentation, traffic mirroring | Complete |

## Repository Structure

```text
Applied-Network-Security/
├── README.md
└── 01_range_infrastructure/
    ├── README.md
    ├── docker-compose.yml
    └── scripts/
        ├── setup_routing.sh
        └── verify_connectivity.sh
```

## Portfolio Method

Each lab contains:

- A clear objective.
- Infrastructure as code or reproducible commands.
- Verification steps.
- Troubleshooting notes from real failures.
- A short engineering summary suitable for GitHub review.

## Current Highlight

Day 1 builds a segmented cyber range with an attacker network, an IoT/victim network, a monitor network, and a Linux gateway that forwards and mirrors traffic for analysis.
