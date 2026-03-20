#!/usr/bin/env bash

# Thin SSH wrapper for staging remote command execution.
# Keeps workflow YAML simpler and centralizes SSH safety flags.

set -euo pipefail

HOST=""
USER=""
PORT="22"
KEY_FILE=""
REMOTE_COMMAND=""
STEP="init"

log() {
  printf '[remote-exec-staging] %s\n' "$*"
}

print_failure_hints() {
  log "Possible issue categories to investigate:"
  case "$1" in
    validate)
      log "- Input validation: missing arguments, wrong key file path, malformed port."
      ;;
    ssh-connect)
      log "- SSH connectivity/auth: host unreachable, wrong user/key, blocked port, host key mismatch."
      ;;
    remote-run)
      log "- Remote command execution: directory permission, docker permission, compose file/env missing."
      log "- Application readiness: healthcheck endpoint not reachable after deploy."
      ;;
    *)
      log "- General staging execution issue: inspect workflow logs and remote server logs."
      ;;
  esac
}

on_error() {
  local exit_code=$?
  log "ERROR: command failed at step '${STEP}' (exit code: ${exit_code})."
  print_failure_hints "$STEP"
  exit "$exit_code"
}

trap on_error ERR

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
  STEP="validate"
  log "ERROR: --host, --user, --key-file and --command are required"
  usage
  exit 2
fi

if [[ ! -f "$KEY_FILE" ]]; then
  STEP="validate"
  log "ERROR: key file not found: $KEY_FILE"
  exit 2
fi

require_command ssh

STEP="ssh-connect"
log "Connecting to staging host using SSH (user=${USER}, host=${HOST}, port=${PORT})..."

STEP="remote-run"
log "Executing remote deployment command..."
ssh \
  -i "$KEY_FILE" \
  -p "$PORT" \
  -o BatchMode=yes \
  -o IdentitiesOnly=yes \
  -o StrictHostKeyChecking=yes \
  "${USER}@${HOST}" \
  "$REMOTE_COMMAND"

log "SUCCESS: remote command completed."
