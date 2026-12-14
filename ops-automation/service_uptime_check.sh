#!/usr/bin/env bash
# Check TCP port reachability and optional HTTP health endpoints from a target list.

set -euo pipefail

TIMEOUT_SEC="${TIMEOUT_SEC:-3}"

usage() {
  echo "Usage: $0 host:port [host:port ...]"
  echo "Example: $0 127.0.0.1:22 127.0.0.1:80"
}

if [[ $# -eq 0 ]]; then
  usage
  exit 1
fi

check_tcp_port() {
  local host="$1"
  local port="$2"
  if command -v nc >/dev/null 2>&1; then
    nc -z -w "$TIMEOUT_SEC" "$host" "$port" >/dev/null 2>&1
  else
    python3 -c "import socket, sys; s = socket.create_connection((sys.argv[1], int(sys.argv[2])), timeout=float(sys.argv[3])); s.close()" "$host" "$port" "$TIMEOUT_SEC" >/dev/null 2>&1
  fi
}

failures=0
for target in "$@"; do
  host="${target%%:*}"
  port="${target##*:}"
  if [[ -z "$host" || -z "$port" || "$host" == "$port" ]]; then
    echo "[INVALID] $target (expected host:port)" >&2
    failures=$((failures + 1))
    continue
  fi

  timestamp="$(date -u '+%Y-%m-%dT%H:%M:%SZ')"
  if check_tcp_port "$host" "$port"; then
    echo "$timestamp [UP]   $host:$port"
  else
    echo "$timestamp [DOWN] $host:$port"
    failures=$((failures + 1))
  fi
done

if [[ "$failures" -gt 0 ]]; then
  exit 1
fi
