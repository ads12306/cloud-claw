#!/usr/bin/env bash

# Minimal safe rollback entrypoint.
# Current phase supports controlled image override rollback via Docker Compose.
# This is not a full production-grade rollback orchestrator yet.

set -euo pipefail

COMPOSE_FILE="docker-compose.prod.yml"
ENV_FILE=".env"
PROJECT_NAME="cloud-claw-prod"
TARGET_IMAGE=""
RELEASE_RECORD_FILE="infra/releases/latest.env"
HEALTH_URL="http://127.0.0.1:3001/healthz"
HEALTH_RETRIES=10
HEALTH_INTERVAL=3
APPLY=false

log() {
  printf '[rollback] %s\n' "$*"
}

usage() {
  cat <<'EOF'
Usage: scripts/rollback.sh [options]

Options:
  --compose-file <path>      Compose file path (default: docker-compose.prod.yml)
  --env-file <path>          Env file path (default: .env)
  --project-name <name>      Compose project name (default: cloud-claw-prod)
  --target-image <image:tag> Explicit rollback target image
  --record-file <path>       Release record file (default: infra/releases/latest.env)
  --health-url <url>         Health check URL (default: http://127.0.0.1:3001/healthz)
  --health-retries <count>   Health check retry count (default: 10)
  --health-interval <sec>    Health check retry interval (default: 3)
  --apply                    Execute rollback action
  -h, --help                 Show this help

Record file format (example):
  PREVIOUS_PROD_IMAGE=registry.example.com/cloud-claw:2026.03.20-1
EOF
}

require_command() {
  if ! command -v "$1" >/dev/null 2>&1; then
    log "ERROR: required command not found: $1"
    exit 127
  fi
}

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"

while [[ $# -gt 0 ]]; do
  case "$1" in
    --compose-file)
      COMPOSE_FILE="${2:-}"
      shift 2
      ;;
    --env-file)
      ENV_FILE="${2:-}"
      shift 2
      ;;
    --project-name)
      PROJECT_NAME="${2:-}"
      shift 2
      ;;
    --target-image)
      TARGET_IMAGE="${2:-}"
      shift 2
      ;;
    --record-file)
      RELEASE_RECORD_FILE="${2:-}"
      shift 2
      ;;
    --health-url)
      HEALTH_URL="${2:-}"
      shift 2
      ;;
    --health-retries)
      HEALTH_RETRIES="${2:-}"
      shift 2
      ;;
    --health-interval)
      HEALTH_INTERVAL="${2:-}"
      shift 2
      ;;
    --apply)
      APPLY=true
      shift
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

require_command docker
require_command bash

cd "$ROOT_DIR"

if [[ ! -f "$COMPOSE_FILE" ]]; then
  log "ERROR: compose file not found: $COMPOSE_FILE"
  exit 2
fi

if [[ ! -f "$ENV_FILE" ]]; then
  log "ERROR: env file not found: $ENV_FILE"
  exit 2
fi

if [[ -z "$TARGET_IMAGE" && -f "$RELEASE_RECORD_FILE" ]]; then
  # shellcheck disable=SC1090
  source "$RELEASE_RECORD_FILE"
  TARGET_IMAGE="${PREVIOUS_PROD_IMAGE:-}"
fi

if [[ -z "$TARGET_IMAGE" ]]; then
  log "ERROR: rollback target image is not available."
  log "Provide --target-image or maintain release metadata in $RELEASE_RECORD_FILE."
  log "Current boundary: full automatic rollback requires CI to persist release history."
  exit 2
fi

compose_cmd=(docker compose -p "$PROJECT_NAME" -f "$COMPOSE_FILE" --env-file "$ENV_FILE")
export PROD_IMAGE="$TARGET_IMAGE"

log "Rollback target image: $TARGET_IMAGE"
log "Validating rollback compose configuration..."
"${compose_cmd[@]}" config >/dev/null

if [[ "$APPLY" != true ]]; then
  log "PLAN ONLY: rollback not applied. Re-run with --apply to execute."
  exit 0
fi

log "Applying rollback..."
"${compose_cmd[@]}" up -d

log "Running post-rollback health check..."
bash "${SCRIPT_DIR}/healthcheck.sh" \
  --url "$HEALTH_URL" \
  --retries "$HEALTH_RETRIES" \
  --interval "$HEALTH_INTERVAL"

log "SUCCESS: rollback completed."
