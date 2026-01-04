#!/bin/bash

# Start BSC Node

set -e

DATA_DIR="/var/lib/bsc"

echo "Starting BSC Node..."

# Start via systemd
sudo systemctl start bsc

# Wait for startup
sleep 15

# Check if running
if systemctl is-active --quiet bsc; then
    echo "BSC node started successfully"
    echo ""
    
    # Check sync status
    echo "Sync Status:"
    SYNC=$(curl -s -X POST -H "Content-Type: application/json" \
        --data '{"jsonrpc":"2.0","method":"eth_syncing","params":[],"id":1}' \
        http://localhost:8545 2>/dev/null)
    
    RESULT=$(echo $SYNC | jq -r '.result')
    
    if [ "$RESULT" == "false" ]; then
        echo "  Node is fully synced"
        
        BLOCK=$(curl -s -X POST -H "Content-Type: application/json" \
            --data '{"jsonrpc":"2.0","method":"eth_blockNumber","params":[],"id":1}' \
            http://localhost:8545 2>/dev/null | jq -r '.result')
        
        BLOCK_DEC=$((16#${BLOCK:2}))
        echo "  Current block: ${BLOCK_DEC}"
    else
        CURRENT=$(echo $SYNC | jq -r '.result.currentBlock')
        HIGHEST=$(echo $SYNC | jq -r '.result.highestBlock')
        echo "  Syncing: ${CURRENT} / ${HIGHEST}"
    fi
    
    # Peer count
    PEERS=$(curl -s -X POST -H "Content-Type: application/json" \
        --data '{"jsonrpc":"2.0","method":"net_peerCount","params":[],"id":1}' \
        http://localhost:8545 2>/dev/null | jq -r '.result')
    
    PEER_DEC=$((16#${PEERS:2}))
    echo "  Peers: ${PEER_DEC}"
    
else
    echo "Failed to start BSC node"
    sudo journalctl -u bsc --no-pager -n 50
    exit 1
fi
