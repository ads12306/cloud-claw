# Secrets And Sensitive Config Required

## Purpose

This document defines sensitive inputs needed for real staging/prod deployments.
Do not hardcode these values in repository files, scripts, or workflow YAML.

## Staging Real Deployment Inputs

### GitHub Actions Secrets (Required)

- `STAGING_HOST`
  - Use in workflow: SSH target host for staging deployment.
- `STAGING_SSH_USER`
  - Use in workflow: least-privileged deploy account on staging server.
- `SSH_PRIVATE_KEY`
  - Use in workflow: private key used by GitHub Actions runner for SSH access.
- `STAGING_APP_DIR`
  - Use in workflow: remote deployment directory where repository files are synced.
- `STAGING_ENV_FILE`
  - Use in workflow: full staging `.env` content uploaded to server as `${STAGING_APP_DIR}/.env`.

### GitHub Actions Secrets (Optional)

- `STAGING_SSH_PORT` (default: `22`)
  - Use in workflow: custom SSH port.
- `STAGING_DOCKER_COMPOSE_FILE` (default: `docker-compose.staging.yml`)
  - Use in workflow: override remote compose file path.
- `STAGING_HEALTHCHECK_URL` (default: `http://127.0.0.1:3000/healthz`)
  - Use in workflow: override healthcheck URL used by deploy script.

### Server-Side Requirements (Not Stored In Repo)

- Docker engine + Docker Compose plugin installed on staging server.
- Deploy user is allowed to run docker/compose commands (for example via `docker` group).
- Deploy user has write access to `STAGING_APP_DIR`.
- Optional registry auth already configured on server if private image pulls are required.

## Production Inputs (Ready But Gated)

Production secrets must be isolated from staging secrets and scoped only to the `production` environment.

### GitHub Actions Secrets (Required For Apply/Rollback)

- `PROD_HOST`
  - Use in workflow: SSH target host for production operations.
- `PROD_SSH_USER`
  - Use in workflow: least-privileged deploy account on production server.
- `PROD_SSH_PRIVATE_KEY`
  - Use in workflow: private key used only for production SSH access.
- `PROD_APP_DIR`
  - Use in workflow: remote production deployment directory.
- `PROD_ENV_FILE`
  - Use in workflow: full production `.env` content uploaded during release.

### GitHub Actions Secrets (Optional For Production)

- `PROD_SSH_PORT` (default: `22`)
  - Use in workflow: custom production SSH port.
- `PROD_DOCKER_COMPOSE_FILE` (default: `docker-compose.prod.yml`)
  - Use in workflow: override compose file path on production host.
- `PROD_HEALTHCHECK_URL` (default: `http://127.0.0.1:3001/healthz`)
  - Use in workflow: override post-release healthcheck endpoint.
- `PROD_HEALTHCHECK_TOKEN`
  - Use in workflow: token for protected health endpoint access.
- `REGISTRY_PULL_TOKEN`
  - Use on server: private image registry pull authentication if required.
- `NOTIFICATION_WEBHOOK_URL`
  - Use in workflow: release status notifications.

## Required vs Optional Summary

- Required for real staging deploy now:
  - `STAGING_HOST`
  - `STAGING_SSH_USER`
  - `SSH_PRIVATE_KEY`
  - `STAGING_APP_DIR`
  - `STAGING_ENV_FILE`
- Optional for staging:
  - `STAGING_SSH_PORT`
  - `STAGING_DOCKER_COMPOSE_FILE`
  - `STAGING_HEALTHCHECK_URL`
- Required for production apply/rollback now:
  - `PROD_HOST`
  - `PROD_SSH_USER`
  - `PROD_SSH_PRIVATE_KEY`
  - `PROD_APP_DIR`
  - `PROD_ENV_FILE`
- Optional for production:
  - `PROD_SSH_PORT`
  - `PROD_DOCKER_COMPOSE_FILE`
  - `PROD_HEALTHCHECK_URL`
  - `PROD_HEALTHCHECK_TOKEN`
  - `REGISTRY_PULL_TOKEN`
  - `NOTIFICATION_WEBHOOK_URL`

## Why These Values Must Not Be Committed

- Secrets in Git history are hard to revoke fully and create long-term risk.
- PR review should remain non-sensitive and auditable.
- Environment separation (staging vs production) depends on isolated secret scopes.
- Secure delivery requires controlled injection at runtime, not plaintext in repository files.
