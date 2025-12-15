# Power Monitor

A simple Linux service that monitors network connectivity to detect power outages and initiates graceful system shutdown before UPS battery runs out.

## Problem

You have a UPS (Uninterruptible Power Supply) without USB/serial communication capability. The server cannot detect when it is running on battery power, so it will crash when the battery runs out - potentially corrupting the filesystem.

## Solution

Monitor the network gateway (router). When power goes out:

1. Router loses power and goes offline
2. Server (on UPS) detects gateway is unreachable
3. After 5 minutes of failed pings, server shuts down gracefully
4. Filesystem remains intact

## Requirements

- Linux with systemd
- bash
- ping (usually pre-installed)
- A UPS that does NOT have the router connected to it

## Installation

```bash
git clone https://github.com/YOUR_USERNAME/power-monitor.git
cd power-monitor
./install.sh
```

## Uninstallation

```bash
./uninstall.sh
```

## Configuration

Default settings (edit `power-monitor.sh` or `/usr/local/bin/power-monitor.sh`):

| Variable | Default | Description |
|----------|---------|-------------|
| `GATEWAY` | `192.168.0.1` | IP address to ping (your router) |
| `PING_INTERVAL` | `30` | Seconds between pings |
| `MAX_FAILURES` | `10` | Consecutive failures before shutdown |

**Default timeout:** 10 failures × 30 seconds = **5 minutes**

### Finding Your Gateway

```bash
ip route | grep default
```

### Adjusting Timeout

For a 10-minute timeout, you could set:
- `PING_INTERVAL=30` and `MAX_FAILURES=20`, or
- `PING_INTERVAL=60` and `MAX_FAILURES=10`

After editing, restart the service:

```bash
sudo systemctl restart power-monitor
```

## Usage

### Check Status

```bash
sudo systemctl status power-monitor
```

### View Logs

```bash
# Follow logs in real-time
journalctl -u power-monitor -f

# View recent logs
journalctl -u power-monitor --since "1 hour ago"
```

### Stop/Start Service

```bash
sudo systemctl stop power-monitor
sudo systemctl start power-monitor
sudo systemctl restart power-monitor
```

### Disable on Boot

```bash
sudo systemctl disable power-monitor
```

## How It Works

```
┌─────────────┐     ┌─────────────┐     ┌─────────────┐
│   Server    │────▶│   Router    │────▶│  Internet   │
│   (on UPS)  │     │ (no UPS)    │     │             │
└─────────────┘     └─────────────┘     └─────────────┘
      │                   │
      │    ping every     │
      │    30 seconds     │
      │◀─────────────────▶│
      │                   │
      │   Power outage\!   │
      │        ┌──────────┴──────────┐
      │        │  Router loses       │
      │        │  power instantly    │
      │        └─────────────────────┘
      │
      │   Ping fails...
      │   failure_count++
      │
      │   After 5 minutes (10 failures):
      │   shutdown -P now
      │
      ▼
┌─────────────┐
│  Graceful   │
│  Shutdown   │
│  ✓ Clean    │
└─────────────┘
```

## Important Notes

1. **Router must NOT be on the same UPS** - otherwise it won't lose power and the detection won't work.

2. **False positives** - If your router crashes or internet goes down for other reasons, the server will shut down. This is an acceptable trade-off for filesystem safety.

3. **UPS battery capacity** - Ensure your timeout (default 5 min) is less than your UPS runtime. A 650VA UPS typically provides 10-30 minutes depending on server load.

4. **Filesystem safety** - The graceful shutdown (`shutdown -P now`) properly syncs disks and unmounts filesystems, preventing corruption.

## Troubleshooting

### Service won't start

Check logs:
```bash
journalctl -u power-monitor -e
```

### Wrong gateway IP

Find your gateway:
```bash
ip route | grep default
```

Edit the script and restart:
```bash
sudo nano /usr/local/bin/power-monitor.sh
sudo systemctl restart power-monitor
```

### Test the shutdown (CAREFUL\!)

To test, you can temporarily set `MAX_FAILURES=2` and unplug your router. The server will shut down after ~1 minute.

## License

MIT
