#!/usr/bin/env bash
# disk-watcher.sh - log any filesystem above THRESHOLD % used (default 85).
# disk-watcher.sh: log any filesystem above THRESHOLD % used.
set -euo pipefail
THRESHOLD="${THRESHOLD:-85}"
LOGFILE="${LOGFILE:-/tmp/disk-watcher.log}"
alert=false
echo "=== Disk check $(date) ===" >> "$LOGFILE"
while read -r dev _ _ _ use mount; do
  pct="${use%\%}"
  if (( pct > THRESHOLD )); then
    echo "ALERT: $mount ($dev) at ${pct}%" | tee -a "$LOGFILE"
    alert=true
  fi
done < <(df -P -x tmpfs -x devtmpfs -x squashfs -x iso9660 | tail -n +2)
$alert || echo "All good: everything below ${THRESHOLD}%" | tee -a "$LOGFILE"
echo "----------------------------------" >> "$LOGFILE"
$alert && exit 1 || exit 0   # non-zero exit lets cron/monitoring react
