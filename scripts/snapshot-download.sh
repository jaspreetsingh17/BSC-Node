#!/bin/bash

# BSC Snapshot Download Script
# Downloads pre-synced blockchain data for fast setup

set -e

DATA_DIR="/var/lib/bsc"
SNAPSHOT_TYPE="geth"  # Options: geth, erigon

echo "BSC Snapshot Download"
echo "====================="
echo ""
echo "This will download a BSC mainnet snapshot."
echo "Required space: approximately 1.5TB"
echo ""

# Check available space
AVAILABLE=$(df -BG ${DATA_DIR} | tail -1 | awk '{print $4}' | sed 's/G//')
echo "Available disk space: ${AVAILABLE}GB"

if [ "$AVAILABLE" -lt 2000 ]; then
    echo "WARNING: Less than 2TB available. BSC requires significant storage."
    read -p "Continue anyway? (y/n) " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        exit 1
    fi
fi

# Stop node if running
echo "Stopping BSC node..."
sudo systemctl stop bsc 2>/dev/null || true

# Get snapshot URL from BNB Chain
echo ""
echo "Fetching latest snapshot information..."
SNAPSHOT_URL=$(curl -s https://github.com/bnb-chain/bsc-snapshots/blob/main/README.md 2>/dev/null | grep -oP 'https://[^"]+geth-.*\.tar\.lz4' | head -1)

if [ -z "$SNAPSHOT_URL" ]; then
    echo "Using default snapshot endpoint..."
    SNAPSHOT_URL="https://pub-c0627345c16f47ab858c9469133073a8.r2.dev/geth-mainnet-prune-ancient-latest.tar.lz4"
fi

echo "Snapshot URL: ${SNAPSHOT_URL}"
echo ""

# Backup existing data
if [ -d "${DATA_DIR}/data/geth" ]; then
    echo "Backing up existing data..."
    sudo mv ${DATA_DIR}/data/geth ${DATA_DIR}/data/geth.backup.$(date +%Y%m%d)
fi

# Create data directory
sudo mkdir -p ${DATA_DIR}/data

# Download and extract snapshot
echo "Downloading snapshot (this may take several hours)..."
cd ${DATA_DIR}/data

aria2c -x 16 -s 16 "${SNAPSHOT_URL}" -o snapshot.tar.lz4

echo ""
echo "Extracting snapshot..."
pv snapshot.tar.lz4 | lz4 -d - | tar -xf -

# Cleanup
rm -f snapshot.tar.lz4

# Set permissions
sudo chown -R bsc:bsc ${DATA_DIR}

echo ""
echo "Snapshot extraction complete!"
echo ""
echo "Start the node with: sudo systemctl start bsc"
