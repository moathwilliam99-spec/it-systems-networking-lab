#!/usr/bin/env bash
# Audit basic Linux file, binary string, and log-search utilities in a temp workspace.

set -euo pipefail

WORK_DIR="${1:-/tmp/linux_text_audit}"
mkdir -p "$WORK_DIR"

{
  echo "System: $(uname -s) $(uname -r)"
  echo "Date: $(date -u '+%Y-%m-%dT%H:%M:%SZ')"
}

cat > "$WORK_DIR/sample.txt" <<'EOF'
Linux file and log inspection utility.
Line 2: normal service startup completed.
Line 3: warning threshold reached on disk /var.
Line 4: error code 503 from upstream gateway.
EOF

{
  echo "$(date '+%Y-%m-%d %H:%M:%S') INFO service=sshd status=running"
  echo "$(date '+%Y-%m-%d %H:%M:%S') WARN service=disk usage=84%"
  echo "$(date '+%Y-%m-%d %H:%M:%S') ERROR service=nginx status=502"
} > "$WORK_DIR/events.log"

echo "=== Log entries (newest first) ==="
if command -v tac >/dev/null 2>&1; then
  tac "$WORK_DIR/events.log"
else
  tail -r "$WORK_DIR/events.log"
fi

echo "=== Regex matches (WARN/ERROR or numbers) ==="
grep -E "WARN|ERROR" "$WORK_DIR/events.log" || true
grep -E "[0-9]+" "$WORK_DIR/sample.txt" || true

dd if=/dev/urandom of="$WORK_DIR/sample.bin" bs=1024 count=64 status=none
echo "=== Sample binary size and extracted ASCII string count ==="
ls -lh "$WORK_DIR/sample.bin"
strings "$WORK_DIR/sample.bin" | wc -l
