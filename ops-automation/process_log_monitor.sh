#!/usr/bin/env bash
# Cron-ready host health snapshot: uptime, disk usage, top CPU processes, and log error counts.

set -euo pipefail

LOG_FILE="${1:-}"
DISK_WARN_PCT="${DISK_WARN_PCT:-80}"

echo "=== Host Health Snapshot ($(date '+%Y-%m-%d %H:%M:%S')) ==="
echo "Hostname: $(hostname)"
echo "Uptime: $(uptime)"

echo
echo "=== Disk Usage (Alert >= ${DISK_WARN_PCT}%) ==="
df -h | awk -v threshold="$DISK_WARN_PCT" '
NR==1 { print; next }
{
  pct = $5
  gsub(/%/, "", pct)
  if (pct + 0 >= threshold) {
    print "[ALERT] " $0
  } else {
    print "        " $0
  }
}'

echo
echo "=== Top 5 Processes by CPU ==="
if ps -eo pid,comm,%cpu,%mem --sort=-%cpu >/dev/null 2>&1; then
  ps -eo pid,comm,%cpu,%mem --sort=-%cpu | awk 'NR<=6 {print}'
else
  ps -eo pid,comm,%cpu,%mem -r | awk 'NR<=6 {print}'
fi

if [[ -n "$LOG_FILE" ]]; then
  if [[ ! -r "$LOG_FILE" ]]; then
    echo "Error: cannot read log file '$LOG_FILE'" >&2
    exit 1
  fi
  echo
  echo "=== Log Summary: $LOG_FILE ==="
  printf "ERROR lines: %s\n" "$(grep -c -i 'error' "$LOG_FILE" || true)"
  printf "WARN lines:  %s\n" "$(grep -c -i 'warn' "$LOG_FILE" || true)"
  echo "Recent matches:"
  grep -iE 'error|warn|fail' "$LOG_FILE" | tail -n 5 || echo "No recent warnings or errors."
fi
