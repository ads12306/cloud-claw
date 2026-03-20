#!/usr/bin/env bash

# Thin SSH wrapper for staging remote command execution.
# Keeps workflow YAML simpler and centralizes SSH safety flags.

set -euo pipefail

HOST=""
USER=""
PORT="22"
KEY_FILE=""
REMOTE_COMMAND=""

log() {
  printf '[remote-exec-staging] %s\n' "$*"
}

usage() {
  cat <<'EOF'
Usage: scripts/remote-exec-staging.sh [options]

Options:
  --host <host>           Staging host
  --user <user>           Deploy user
  --port <port>           SSH port (default: 22)
  --key-file <path>       Private key file path
  --command <string>      Command to run on remote server
  -h, --help              Show this help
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
    --host)
      HOST="${2:-}"
      shift 2
      ;;
    --user)
      USER="${2:-}"
      shift 2
      ;;
    --port)
      PORT="${2:-}"
      shift 2
      ;;
    --key-file)
      KEY_FILE="${2:-}"
      shift 2
      ;;
    --command)
      REMOTE_COMMAND="${2:-}"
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

if [[ -z "$HOST" || -z "$USER" || -z "$KEY_FILE" || -z "$REMOTE_COMMAND" ]]; then
  log "ERROR: --host, --user, --key-file and --command are required"
  usage
  exit 2
fi

if [[ ! -f "$KEY_FILE" ]]; then
  log "ERROR: key file not found: $KEY_FILE"
  exit 2
fi

require_command ssh

ssh \
  -i "$KEY_FILE" \
  -p "$PORT" \
  -o BatchMode=yes \
  -o IdentitiesOnly=yes \
  -o StrictHostKeyChecking=yes \
  "${USER}@${HOST}" \
  "$REMOTE_COMMAND"
