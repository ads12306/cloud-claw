#!/usr/bin/env bash

# Staging deployment script (local/CI friendly).
# It deploys with Docker Compose and validates service health.

set -euo pipefail

COMPOSE_FILE="docker-compose.staging.yml"
ENV_FILE=".env"
PROJECT_NAME="cloud-claw-staging"
HEALTH_URL="http://127.0.0.1:3000/healthz"
HEALTH_RETRIES=10
HEALTH_INTERVAL=3
BUILD_FLAG=false
SKIP_HEALTHCHECK=false
WORKDIR=""
STEP="init"

log() {
  printf '[deploy-staging] %s\n' "$*"
}

warn() {
  printf '[deploy-staging] WARN: %s\n' "$*"
}

print_failure_hints() {
  log "Most likely issue categories:"
  case "$1" in
    validate)
      log "- Input/config: missing compose/env file, wrong workdir, invalid arguments."
      ;;
    compose-up)
      log "- Docker/Compose: daemon unavailable, image pull/build failure, permission denied."
      ;;
    healthcheck)
      log "- Healthcheck: app failed to start, wrong endpoint/port, dependency not ready."
      ;;
    *)
      log "- General deploy issue: inspect docker compose output and server logs."
      ;;
  esac
}

on_error() {
  local exit_code=$?
  log "ERROR: deployment failed at step '${STEP}' (exit code: ${exit_code})."
  print_failure_hints "$STEP"
  exit "$exit_code"
}

trap on_error ERR

usage() {
  cat <<'EOF'
Usage: scripts/deploy-staging.sh [options]

Options:
  --compose-file <path>      Compose file path (default: docker-compose.staging.yml)
  --env-file <path>          Env file path (default: .env)
  --project-name <name>      Compose project name (default: cloud-claw-staging)
  --health-url <url>         Health check URL (default: http://127.0.0.1:3000/healthz)
  --health-retries <count>   Health check retry count (default: 10)
  --health-interval <sec>    Health check retry interval (default: 3)
  --workdir <path>           Working directory where compose files live
  --skip-healthcheck         Skip post-deploy health verification
  --build                    Build images before startup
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
    --workdir)
      WORKDIR="${2:-}"
      shift 2
      ;;
    --skip-healthcheck)
      SKIP_HEALTHCHECK=true
      shift
      ;;
    --build)
      BUILD_FLAG=true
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

if [[ -n "$WORKDIR" ]]; then
  cd "$WORKDIR"
fi

if [[ ! -f "$COMPOSE_FILE" ]]; then
  STEP="validate"
  log "ERROR: compose file not found: $COMPOSE_FILE"
  exit 2
fi

if [[ ! -f "$ENV_FILE" ]]; then
  STEP="validate"
  log "ERROR: env file not found: $ENV_FILE"
  log "HINT: copy .env.example to .env and fill non-secret values."
  exit 2
fi

compose_cmd=(docker compose -p "$PROJECT_NAME" -f "$COMPOSE_FILE" --env-file "$ENV_FILE")
up_args=(up -d)

if [[ "$BUILD_FLAG" == true ]]; then
  up_args+=(--build)
fi

log "Deploying staging stack..."
STEP="compose-up"
"${compose_cmd[@]}" "${up_args[@]}"

if [[ "$SKIP_HEALTHCHECK" == true ]]; then
  log "Skipping health check by request (--skip-healthcheck)."
  log "SUCCESS: staging deployment completed (without health verification)."
  exit 0
fi

log "Running post-deploy health check..."
STEP="healthcheck"
if ! bash "${SCRIPT_DIR}/healthcheck.sh" \
  --url "$HEALTH_URL" \
  --retries "$HEALTH_RETRIES" \
  --interval "$HEALTH_INTERVAL"; then
  log "ERROR: healthcheck failed for URL: $HEALTH_URL"
  warn "Collecting quick diagnostic context..."
  "${compose_cmd[@]}" ps || true
  "${compose_cmd[@]}" logs --tail 80 || true
  log "HINT: verify app bind port, env values, dependency readiness, and health endpoint path."
  exit 1
fi

log "SUCCESS: staging deployment completed."
