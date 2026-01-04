# BSC Node Troubleshooting

## Common Issues

### Node Not Syncing

**Symptom**: Block height not increasing or sync very slow

**Solutions**:
1. Ensure NVMe SSD is being used (HDD will not work)
2. Increase cache size if RAM available
3. Check peer connections
4. Consider downloading a snapshot

```bash
# Check sync status
curl -X POST -H "Content-Type: application/json" \
    --data '{"jsonrpc":"2.0","method":"eth_syncing","params":[],"id":1}' \
    http://localhost:8545

# Check peers
curl -X POST -H "Content-Type: application/json" \
    --data '{"jsonrpc":"2.0","method":"net_peerCount","params":[],"id":1}' \
    http://localhost:8545
```

### High Disk I/O

**Symptom**: System becomes unresponsive, high iowait

**Solutions**:
1. BSC requires high-performance NVMe (500k+ IOPS)
2. Enable pruning options
3. Use pruneancient flag
4. Consider RAID setup for better I/O

### Out of Memory

**Symptom**: Node crashes with OOM

**Solutions**:
1. BSC requires minimum 64GB RAM
2. Reduce cache settings
3. Enable swap (temporary solution)
4. Upgrade hardware

```bash
# Reduce cache in config or command line
--cache 4000
```

### Database Corruption

**Symptom**: Node fails with database errors

**Solutions**:
1. Stop the node
2. Download fresh snapshot
3. Clear existing data and restore

```bash
sudo systemctl stop bsc
rm -rf /var/lib/bsc/data/geth/chaindata
# Download and restore snapshot
```

### Peer Connection Issues

**Symptom**: Low or zero peers

**Solutions**:
1. Check firewall allows port 30311
2. Verify bootstrap nodes in config
3. Check network connectivity
4. Add static peers manually

```bash
# Check if port is open
sudo ufw status
netstat -tlnp | grep 30311
```

### RPC Errors

**Symptom**: RPC requests failing or timing out

**Solutions**:
1. Check node is running and synced
2. Verify RPC is enabled in config
3. Check rate limiting
4. Increase timeout values

### Ancient Data Missing

**Symptom**: Cannot query old blocks

**Solutions**:
1. This is expected if using pruneancient
2. For historical queries, run archive node
3. Use third-party archive RPC providers

## Performance Tuning

### Recommended Settings for 128GB RAM

```toml
[Eth]
DatabaseCache = 8192
TrieCleanCache = 4096
TrieDirtyCache = 2048
SnapshotCache = 2048
```

### Recommended Settings for 64GB RAM

```toml
[Eth]
DatabaseCache = 4096
TrieCleanCache = 2048
TrieDirtyCache = 1024
SnapshotCache = 1024
```

### Disk Performance Check

```bash
# Test disk speed
sudo hdparm -Tt /dev/nvme0n1

# Check I/O wait
iostat -x 1
```

## Fast Sync Tips

1. Use latest snapshot from official sources
2. Enable snap sync mode
3. Use tries-verify-mode none for initial sync
4. Ensure sufficient CPU and I/O

## Useful Commands

```bash
# Check node version
bsc version

# View logs
sudo journalctl -u bsc -f

# Check block number
curl -X POST -H "Content-Type: application/json" \
    --data '{"jsonrpc":"2.0","method":"eth_blockNumber","params":[],"id":1}' \
    http://localhost:8545

# Check gas price
curl -X POST -H "Content-Type: application/json" \
    --data '{"jsonrpc":"2.0","method":"eth_gasPrice","params":[],"id":1}' \
    http://localhost:8545

# Admin peers info
curl -X POST -H "Content-Type: application/json" \
    --data '{"jsonrpc":"2.0","method":"admin_peers","params":[],"id":1}' \
    http://localhost:8545

# Check disk usage
du -sh /var/lib/bsc/data/geth/*
```

## Log Locations

- Systemd logs: `journalctl -u bsc`
- Metrics: `http://localhost:6060/debug/metrics`

## Snapshot Sources

Official BSC snapshots:
- https://github.com/bnb-chain/bsc-snapshots

Community snapshots:
- Various snapshot providers (check BNB Chain documentation)
