#\!/bin/bash
#
# Uninstall power-monitor service
#

set -e

echo "Uninstalling power-monitor..."

# Stop and disable service
sudo systemctl stop power-monitor 2>/dev/null || true
sudo systemctl disable power-monitor 2>/dev/null || true

# Remove files
sudo rm -f /usr/local/bin/power-monitor.sh
sudo rm -f /etc/systemd/system/power-monitor.service

# Reload systemd
sudo systemctl daemon-reload

echo "Done\! power-monitor has been uninstalled."
