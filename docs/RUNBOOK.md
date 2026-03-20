# Runbook

## Scope

This runbook defines staging operational usage after Phase 4 validation and keeps production in controlled placeholder mode.
It does not authorize direct manual production server changes.

## CI Workflow Triggers

- `ci.yml`
  - Trigger: `pull_request`
  - Purpose: validate shell syntax and docker compose config.
- `deploy-staging.yml`
  - Trigger: `push` to `main`/`master`, `workflow_dispatch`
  - Purpose: local demo checks + real staging remote deploy when required secrets are present.
- `deploy-prod.yml`
  - Trigger: `workflow_dispatch` only
  - Purpose: controlled production entrypoint placeholder.

## Staging Real Integration Prerequisites

Required GitHub Secrets:
- `STAGING_HOST`
- `STAGING_SSH_USER`
- `SSH_PRIVATE_KEY`
- `STAGING_APP_DIR`
- `STAGING_ENV_FILE`

Optional GitHub Secrets:
- `STAGING_SSH_PORT`
- `STAGING_DOCKER_COMPOSE_FILE`
- `STAGING_HEALTHCHECK_URL`

See `docs/SECRETS_REQUIRED.md` for details.

## Staging Server Requirements

- Linux server with Docker engine and Docker Compose plugin installed.
- Dedicated non-root deploy user.
- Deploy user can SSH and has read/write permission to `STAGING_APP_DIR`.
- Deploy user can run Docker/Compose commands.
- Network allows GitHub Actions runner SSH access.

## Staging Daily Usage (Post-Acceptance)

- Use `workflow_dispatch` for controlled manual staging release.
- Use push-trigger deployment for continuous integration on main branch merges.
- Keep `.env` values in secrets only; do not commit runtime env files.
- Review workflow logs after every staging deployment.

## Standard Repeat Deployment Procedure

1. Confirm service-impacting changes are merged.
2. Trigger `Deploy Staging` workflow.
3. Confirm `Evaluate Secrets Readiness` is `ready=true`.
4. Confirm remote steps completed:
   - `Prepare SSH`
   - `Sync Repository To Staging Host`
   - `Upload Environment File To Staging Host`
   - `Execute Remote Staging Deploy`
5. Validate staging health endpoint.
6. Validate core application smoke paths.

## Where To Look First On Failure

1. GitHub Actions job/step where failure occurred.
2. `Execute Remote Staging Deploy` output for script context.
3. Server-side `docker compose ps` and container logs.
4. Staging `.env` integrity and healthcheck URL.
5. SSH connectivity and deploy user permission scope.

## First-Time Staging Integration Steps

1. Create deploy user and grant minimum required permissions.
2. Prepare `STAGING_APP_DIR` with correct owner/group.
3. Install Docker + Compose plugin.
4. Configure required GitHub Secrets.
5. Trigger `Deploy Staging` via `workflow_dispatch`.
6. Verify deployment and health endpoint response.

## Staging Deployment Script Usage

Command:

```bash
bash scripts/deploy-staging.sh --build
```

Common options:

```bash
bash scripts/deploy-staging.sh \
  --compose-file docker-compose.staging.yml \
  --env-file .env \
  --project-name cloud-claw-staging \
  --health-url http://127.0.0.1:3000/healthz \
  --health-retries 10 \
  --health-interval 3 \
  --build
```

Behavior:
- Uses Docker Compose to start staging stack.
- Runs health check after deployment.
- Prints diagnostics (`compose ps` and logs tail) on healthcheck failure.
- Fails fast with non-zero exit code.

## Healthcheck Usage

```bash
bash scripts/healthcheck.sh --url http://127.0.0.1:3000/healthz
```

Exit codes:
- `0`: healthy
- `1`: unhealthy after retries
- `2`: invalid arguments
- `127`: missing required command

## Staging Validation Checklist (Reusable)

### Expected Signals When Secrets Are Missing

- `staging-remote-deploy` shows missing secret classes.
- Workflow outputs explicit skip message.
- No remote deployment steps are executed.

### Expected Signals When Secrets Are Present

- `Evaluate Secrets Readiness` outputs `ready=true`.
- Remote SSH/rsync/env upload/deploy steps execute.
- Final status confirms remote deployment path executed.

### GitHub Actions Steps To Verify

- `staging-local-demo`
  - `Validate Script Syntax`
  - `Validate Staging Compose`
  - `Local Staging Deploy Demo`
- `staging-remote-deploy`
  - `Evaluate Secrets Readiness`
  - `Prepare SSH`
  - `Sync Repository To Staging Host`
  - `Execute Remote Staging Deploy`

### Server-Side Verification

1. Enter `STAGING_APP_DIR` and check updated files.
2. Run `docker compose -f <compose-file> ps`.
3. Check recent logs: `docker compose -f <compose-file> logs --tail 100`.
4. Validate healthcheck endpoint response.

### Troubleshooting Order: Healthcheck Failure

1. Confirm containers are running.
2. Check app startup logs.
3. Validate `.env` values.
4. Validate health URL and port mapping.
5. Verify dependency readiness.

### Troubleshooting Order: rsync / SSH Failure

1. Validate host/user/port values.
2. Validate key format and authorized key mapping.
3. Validate network/firewall/SSH daemon.
4. Validate `STAGING_APP_DIR` permissions.
5. Validate host key and `known_hosts` consistency.

## Production Entrypoint Status

- `deploy-prod.yml` and `scripts/deploy-prod.sh` remain controlled placeholders.
- Real production deployment is not enabled in current phase.

## Known Limitations

- Current app service is still a minimal runtime skeleton.
- Rollback remains baseline and depends on release metadata.
- Full production release hardening is intentionally deferred.
