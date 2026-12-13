#!/usr/bin/env bash
# safe-upgrade.sh
# Non-interactive update/upgrade with controlled reboot.
# Reboots only when the OS reports a reboot is required (e.g. new kernel).
set -euo pipefail

LOG=/var/log/safe-upgrade.log
echo "=== safe-upgrade started $(date) ===" | tee -a "$LOG"

export DEBIAN_FRONTEND=noninteractive
apt-get update >> "$LOG" 2>&1
apt-get -y upgrade >> "$LOG" 2>&1

if [[ -f /var/run/reboot-required ]]; then
  echo "Reboot required ($(tr '\n' ' ' < /var/run/reboot-required.pkgs 2>/dev/null)) - rebooting in 5 minutes" | tee -a "$LOG"
  shutdown -r +5 "Automated reboot after updates (safe-upgrade.sh)"
else
  echo "Upgrade completed - no reboot required, staying online" | tee -a "$LOG"
fi
