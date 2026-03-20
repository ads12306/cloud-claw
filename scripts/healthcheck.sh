#!/usr/bin/env bash

# Health check utility for CI/CD and local scripts.
# This script checks /healthz by default and exits non-zero on failure.

set -euo pipefail

URL="http://127.0.0.1:3000/healthz"
RETRIES=10
INTERVAL=3
TIMEOUT=5

log() {
  printf '[healthcheck] %s\n' "$*"
}

usage() {
  cat <<'EOF'
Usage: scripts/healthcheck.sh [options]

Options:
  --url <url>            Health endpoint URL (default: http://127.0.0.1:3000/healthz)
  --retries <count>      Retry count before failure (default: 10)
  --interval <seconds>   Wait time between retries (default: 3)
  --timeout <seconds>    Per-request timeout (default: 5)
  -h, --help             Show this help
EOF
}

require_command() {
  if ! command -v "$1" >/dev/null 2>&1; then
    log "ERROR: required command not found: $1"
    exit 127
  fi
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --url)
      URL="${2:-}"
      shift 2
      ;;
    --retries)
      RETRIES="${2:-}"
      shift 2
      ;;
    --interval)
      INTERVAL="${2:-}"
      shift 2
      ;;
    --timeout)
      TIMEOUT="${2:-}"
      shift 2
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      log "ERROR: unknown argument: $1"
      usage
      exit 2
      ;;
  esac
done

require_command curl

if ! [[ "$RETRIES" =~ ^[0-9]+$ ]] || ! [[ "$INTERVAL" =~ ^[0-9]+$ ]] || ! [[ "$TIMEOUT" =~ ^[0-9]+$ ]]; then
  log "ERROR: retries/interval/timeout must be non-negative integers"
  exit 2
fi

attempt=1
while [[ "$attempt" -le "$RETRIES" ]]; do
  if curl --silent --show-error --fail --max-time "$TIMEOUT" "$URL" >/dev/null; then
    log "OK: endpoint is healthy: $URL (attempt ${attempt}/${RETRIES})"
    exit 0
  fi

  log "WARN: health check failed for $URL (attempt ${attempt}/${RETRIES})"
  if [[ "$attempt" -lt "$RETRIES" ]]; then
    sleep "$INTERVAL"
  fi
  attempt=$((attempt + 1))
done

log "ERROR: endpoint did not become healthy after ${RETRIES} attempts: $URL"
exit 1
