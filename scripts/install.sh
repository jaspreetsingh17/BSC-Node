#!/bin/bash

# BSC Node Installation Script
# Tested on Ubuntu 22.04 LTS

set -e

BSC_VERSION="1.3.10"
DATA_DIR="/var/lib/bsc"
CONFIG_DIR="/etc/bsc"
NETWORK="mainnet"

echo "Installing BSC Node ${BSC_VERSION}..."

# Update system
sudo apt update && sudo apt upgrade -y

# Install dependencies
sudo apt install -y \
    wget \
    curl \
    unzip \
    aria2 \
    jq \
    pv \
    lz4

# Create bsc user
if ! id "bsc" &>/dev/null; then
    sudo useradd -r -m -s /bin/bash bsc
fi

# Create directories
sudo mkdir -p ${DATA_DIR}/data
sudo mkdir -p ${CONFIG_DIR}

# Download BSC binary
cd /tmp
wget https://github.com/bnb-chain/bsc/releases/download/v${BSC_VERSION}/geth_linux
sudo mv geth_linux /usr/local/bin/bsc
sudo chmod +x /usr/local/bin/bsc

# Verify installation
bsc version

# Download mainnet config files
cd ${CONFIG_DIR}
sudo wget https://github.com/bnb-chain/bsc/releases/download/v${BSC_VERSION}/mainnet.zip
sudo unzip mainnet.zip
sudo rm mainnet.zip

# Copy custom configuration
sudo cp ../config/config.toml ${CONFIG_DIR}/config.toml

# Initialize node with genesis
sudo -u bsc bsc init --datadir ${DATA_DIR}/data ${CONFIG_DIR}/genesis.json

# Set permissions
sudo chown -R bsc:bsc ${DATA_DIR}
sudo chown -R bsc:bsc ${CONFIG_DIR}

# Install systemd service
sudo cp ../systemd/bsc.service /etc/systemd/system/
sudo systemctl daemon-reload
sudo systemctl enable bsc

# Configure firewall
sudo ufw allow 30311/tcp
sudo ufw allow 30311/udp

echo ""
echo "Installation complete!"
echo ""
echo "IMPORTANT: BSC requires significant disk I/O. NVMe SSD is mandatory."
echo ""
echo "For fast sync, download a snapshot first:"
echo "  ./scripts/snapshot-download.sh"
echo ""
echo "Or start with snap sync (slower):"
echo "  sudo systemctl start bsc"
