#!/bin/bash
#
# Install power-monitor service
#

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "Installing power-monitor..."

# Copy script
sudo cp "$SCRIPT_DIR/power-monitor.sh" /usr/local/bin/
sudo chmod +x /usr/local/bin/power-monitor.sh

# Copy service
sudo cp "$SCRIPT_DIR/power-monitor.service" /etc/systemd/system/

# Reload systemd
sudo systemctl daemon-reload

# Enable and start service
sudo systemctl enable power-monitor
sudo systemctl start power-monitor

echo "Done! Checking status..."
sudo systemctl status power-monitor --no-pager
