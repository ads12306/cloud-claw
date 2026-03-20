#!/usr/bin/env bash

# Production deployment entrypoint (safe placeholder).
# This script is intentionally designed as a controlled CI/CD entry and does
# NOT represent direct manual production server operations.

set -euo pipefail

COMPOSE_FILE="docker-compose.prod.yml"
ENV_FILE=".env"
PROJECT_NAME="cloud-claw-prod"
PROD_IMAGE_OVERRIDE=""
HEALTH_URL="http://127.0.0.1:3001/healthz"
HEALTH_RETRIES=10
HEALTH_INTERVAL=3
RUN_MODE="plan"
ALLOW_APPLY=false

log() {
  printf '[deploy-prod] %s\n' "$*"
}

warn() {
  printf '[deploy-prod] WARN: %s\n' "$*"
}

usage() {
  cat <<'EOF'
Usage: scripts/deploy-prod.sh [options]

This is a safety-first controlled entrypoint.
Default mode is "plan" (dry run style). Use --apply only in approved CI gates.

Options:
  --compose-file <path>      Compose file path (default: docker-compose.prod.yml)
  --env-file <path>          Env file path (default: .env)
  --project-name <name>      Compose project name (default: cloud-claw-prod)
  --prod-image <image:tag>   Override PROD_IMAGE for release rollout
  --health-url <url>         Health check URL (default: http://127.0.0.1:3001/healthz)
  --health-retries <count>   Health check retry count (default: 10)
  --health-interval <sec>    Health check retry interval (default: 3)
  --apply                    Execute deployment actions (guarded)
  --plan                     Plan only (default)
  -h, --help                 Show this help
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
    --prod-image)
      PROD_IMAGE_OVERRIDE="${2:-}"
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
      RUN_MODE="apply"
      ALLOW_APPLY=true
      shift
      ;;
    --plan)
      RUN_MODE="plan"
      ALLOW_APPLY=false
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

compose_cmd=(docker compose -p "$PROJECT_NAME" -f "$COMPOSE_FILE" --env-file "$ENV_FILE")

if [[ -n "$PROD_IMAGE_OVERRIDE" ]]; then
  export PROD_IMAGE="$PROD_IMAGE_OVERRIDE"
  log "Info: PROD_IMAGE override is set to: $PROD_IMAGE_OVERRIDE"
fi

log "Running in mode: $RUN_MODE"
log "Compose file: $COMPOSE_FILE"
log "Env file: $ENV_FILE"
log "Project name: $PROJECT_NAME"
if [[ -n "$PROD_IMAGE_OVERRIDE" ]]; then
  log "Target image override: $PROD_IMAGE_OVERRIDE"
else
  warn "No target image override provided. Existing compose/image settings will be used."
fi

log "Validating compose configuration..."
if ! "${compose_cmd[@]}" config >/dev/null; then
  log "ERROR: compose validation failed."
  log "Possible causes: docker unavailable, invalid compose file, invalid env values."
  exit 1
fi

if [[ "$ALLOW_APPLY" != true ]]; then
  log "Planned actions:"
  log "- validate production compose config"
  log "- do not change running containers"
  if [[ -n "$PROD_IMAGE_OVERRIDE" ]]; then
    log "- on approved apply: deploy image '$PROD_IMAGE_OVERRIDE'"
  else
    log "- on approved apply: deploy according to current compose image settings"
  fi
  log "PLAN ONLY: no deployment actions executed."
  log "Use --apply only in approved CI/CD production workflows."
  exit 0
fi

warn "APPLY MODE ENABLED: this will change running production containers."
log "Applying production deployment command: docker compose up -d"
log "Applying production deployment (controlled entrypoint)..."
"${compose_cmd[@]}" up -d

log "Running post-deploy health check..."
bash "${SCRIPT_DIR}/healthcheck.sh" \
  --url "$HEALTH_URL" \
  --retries "$HEALTH_RETRIES" \
  --interval "$HEALTH_INTERVAL"

log "SUCCESS: controlled production deployment entrypoint finished."
