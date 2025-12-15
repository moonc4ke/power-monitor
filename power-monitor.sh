#!/bin/bash
#
# Power Monitor Script
# Monitors network connectivity to detect power outages
# Initiates graceful shutdown after configurable timeout
#
# Usage: power-monitor.sh [gateway_ip] [ping_interval] [max_failures]
#

GATEWAY="${1:-192.168.0.1}"
PING_INTERVAL="${2:-30}"      # seconds between pings
MAX_FAILURES="${3:-10}"       # failures before shutdown
LOG_TAG="power-monitor"

failure_count=0

log() {
    logger -t "$LOG_TAG" "$1"
    echo "$(date '+%Y-%m-%d %H:%M:%S') - $1"
}

log "Starting power monitor (gateway: $GATEWAY, shutdown after $((MAX_FAILURES * PING_INTERVAL / 60)) min)"

while true; do
    if ping -c 1 -W 5 "$GATEWAY" > /dev/null 2>&1; then
        if [ $failure_count -gt 0 ]; then
            log "Gateway reachable again (was unreachable for $((failure_count * PING_INTERVAL)) seconds)"
        fi
        failure_count=0
    else
        failure_count=$((failure_count + 1))
        log "Gateway unreachable (failure $failure_count/$MAX_FAILURES)"

        if [ $failure_count -ge $MAX_FAILURES ]; then
            log "CRITICAL: Gateway unreachable for $((MAX_FAILURES * PING_INTERVAL / 60)) minutes - initiating shutdown"
            /sbin/shutdown -P now "Power outage detected - emergency shutdown"
            exit 0
        fi
    fi

    sleep $PING_INTERVAL
done
