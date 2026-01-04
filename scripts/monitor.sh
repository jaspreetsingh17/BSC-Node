#!/bin/bash

# BSC Node Monitoring Script

RPC_URL="http://localhost:8545"

while true; do
    clear
    echo "=========================================="
    echo "         BSC Node Monitor"
    echo "=========================================="
    echo ""
    
    # Check if node is running
    if ! systemctl is-active --quiet bsc; then
        echo "WARNING: BSC node is not running!"
        sleep 5
        continue
    fi
    
    echo "Status: Running"
    echo ""
    
    # Sync Status
    echo "SYNC STATUS"
    echo "-----------"
    
    SYNC=$(curl -s -X POST -H "Content-Type: application/json" \
        --data '{"jsonrpc":"2.0","method":"eth_syncing","params":[],"id":1}' \
        ${RPC_URL} 2>/dev/null)
    
    if [ -n "$SYNC" ]; then
        RESULT=$(echo $SYNC | jq -r '.result')
        
        if [ "$RESULT" == "false" ]; then
            echo "Synced: Yes"
            
            BLOCK=$(curl -s -X POST -H "Content-Type: application/json" \
                --data '{"jsonrpc":"2.0","method":"eth_blockNumber","params":[],"id":1}' \
                ${RPC_URL} 2>/dev/null | jq -r '.result')
            
            if [ -n "$BLOCK" ] && [ "$BLOCK" != "null" ]; then
                BLOCK_DEC=$((16#${BLOCK:2}))
                echo "Current Block: ${BLOCK_DEC}"
            fi
        else
            CURRENT_HEX=$(echo $SYNC | jq -r '.result.currentBlock')
            HIGHEST_HEX=$(echo $SYNC | jq -r '.result.highestBlock')
            
            if [ "$CURRENT_HEX" != "null" ]; then
                CURRENT=$((16#${CURRENT_HEX:2}))
                HIGHEST=$((16#${HIGHEST_HEX:2}))
                PROGRESS=$(echo "scale=2; $CURRENT * 100 / $HIGHEST" | bc)
                
                echo "Synced: No"
                echo "Current: ${CURRENT}"
                echo "Highest: ${HIGHEST}"
                echo "Progress: ${PROGRESS}%"
            fi
        fi
    else
        echo "RPC not responding"
    fi
    
    echo ""
    
    # Network Info
    echo "NETWORK"
    echo "-------"
    
    CHAIN_ID=$(curl -s -X POST -H "Content-Type: application/json" \
        --data '{"jsonrpc":"2.0","method":"eth_chainId","params":[],"id":1}' \
        ${RPC_URL} 2>/dev/null | jq -r '.result')
    
    if [ -n "$CHAIN_ID" ] && [ "$CHAIN_ID" != "null" ]; then
        echo "Chain ID: $((16#${CHAIN_ID:2})) (BSC Mainnet)"
    fi
    
    PEERS=$(curl -s -X POST -H "Content-Type: application/json" \
        --data '{"jsonrpc":"2.0","method":"net_peerCount","params":[],"id":1}' \
        ${RPC_URL} 2>/dev/null | jq -r '.result')
    
    if [ -n "$PEERS" ] && [ "$PEERS" != "null" ]; then
        PEER_DEC=$((16#${PEERS:2}))
        echo "Peers: ${PEER_DEC}"
    fi
    
    echo ""
    
    # Gas Price
    echo "GAS"
    echo "---"
    
    GAS=$(curl -s -X POST -H "Content-Type: application/json" \
        --data '{"jsonrpc":"2.0","method":"eth_gasPrice","params":[],"id":1}' \
        ${RPC_URL} 2>/dev/null | jq -r '.result')
    
    if [ -n "$GAS" ] && [ "$GAS" != "null" ]; then
        GAS_DEC=$((16#${GAS:2}))
        GAS_GWEI=$(echo "scale=2; $GAS_DEC / 1000000000" | bc)
        echo "Gas Price: ${GAS_GWEI} Gwei"
    fi
    
    echo ""
    
    # System Resources
    echo "SYSTEM RESOURCES"
    echo "----------------"
    
    BSC_PID=$(pgrep -x bsc)
    if [ -n "$BSC_PID" ]; then
        ps -p $BSC_PID -o %cpu,%mem,rss --no-headers | while read cpu mem rss; do
            echo "CPU: ${cpu}%"
            echo "Memory: ${mem}%"
            echo "RSS: $((rss/1024)) MB"
        done
    fi
    
    echo ""
    echo "STORAGE"
    echo "-------"
    du -sh /var/lib/bsc/data 2>/dev/null | awk '{print "Data: " $1}'
    df -h /var/lib/bsc | tail -1 | awk '{print "Disk Free: " $4}'
    
    echo ""
    echo "Last updated: $(date)"
    echo "Press Ctrl+C to exit"
    
    sleep 30
done
