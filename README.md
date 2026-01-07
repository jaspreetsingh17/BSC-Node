# Binance Smart Chain (BSC) Node Deployment

Complete guide for deploying a BNB Smart Chain full node.

## Overview

BNB Smart Chain (formerly Binance Smart Chain) is an EVM-compatible blockchain running parallel to BNB Beacon Chain. This repository provides everything needed to run a BSC full node for RPC access or validation.

## Requirements

- Ubuntu 22.04 LTS or Debian 12
- 16 CPU cores
- 64GB RAM minimum (128GB recommended)
- 3TB NVMe SSD (high IOPS required)
- 100 Mbps network connection

## Architecture

BSC uses a Proof of Staked Authority (PoSA) consensus mechanism combining delegated proof of stake and proof of authority.

```
                    +------------------+
                    |    BSC Node      |
                    |    (Geth Fork)   |
                    +--------+---------+
                             |
                    +--------+---------+
                    |   EVM Runtime    |
                    +------------------+
```

## Quick Start

```bash
git clone https://github.com/jaspreetsingh17/BSC-Node.git
cd bsc-node
chmod +x scripts/install.sh
./scripts/install.sh
```

## Directory Structure

```
.
├── config/
│   ├── config.toml
│   └── genesis.json
├── scripts/
│   ├── install.sh
│   ├── start.sh
│   ├── snapshot-download.sh
│   └── monitor.sh
├── docker/
│   └── docker-compose.yml
├── systemd/
│   └── bsc.service
└── docs/
    └── troubleshooting.md
```

## Node Types

### Full Node
- Stores recent blockchain state
- Pruned historical data
- Suitable for most use cases

### Archive Node
- Stores complete historical state
- Required for historical queries
- Requires 10TB+ storage

### Fast Node
- Optimized for RPC queries
- Reduced storage requirements
- Uses snapshot sync

## Ports

| Port | Purpose |
|------|---------|
| 30311 | P2P networking |
| 8545 | HTTP RPC |
| 8546 | WebSocket RPC |
| 6060 | Metrics |

## Sync Methods

- **Snap Sync**: Downloads state snapshots (recommended)
- **Full Sync**: Processes all blocks from genesis
- **Snapshot**: Download pre-synced database (fastest)

## Sync Time

Using snapshots: 6-12 hours
Full sync: Several weeks

## License

MIT License
