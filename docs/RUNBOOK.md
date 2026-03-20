# Runbook

## Scope

This runbook defines Phase 4 staging deployment operations and CI workflow boundaries.
It does not authorize direct manual production server changes.

## CI Workflow Triggers

- `ci.yml`
  - Trigger: `pull_request`
  - Purpose: validate shell syntax and docker compose config only.
- `deploy-staging.yml`
  - Trigger: `push` to `main`/`master`, `workflow_dispatch`
  - Purpose: run local demo checks and execute real staging remote deploy when required secrets are present.
- `deploy-prod.yml`
  - Trigger: `workflow_dispatch` only
  - Purpose: controlled production entrypoint with environment approval structure.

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
- A dedicated deploy user (non-root) with minimum permissions:
  - SSH login permission
  - write permission to `STAGING_APP_DIR`
  - permission to run docker/compose commands
- Network access allowing GitHub Actions runner to reach server SSH endpoint.
- Optional: container registry auth pre-configured on staging host for private images.

## Deploy User Minimum Permissions Recommendation

- Use a dedicated account (for example `deploy`) instead of root.
- Restrict writable paths to deployment directory only.
- Restrict SSH key scope to deployment use.
- Avoid shell profiles that require interactive prompts for non-interactive CI sessions.

## First-Time Staging Integration Steps

1. Create deploy user on staging server and grant minimal required permissions.
2. Prepare `STAGING_APP_DIR` and ensure deploy user can read/write it.
3. Install Docker + Compose plugin on staging server.
4. Configure GitHub repository secrets listed above.
5. Configure GitHub `staging` environment protection rules if needed.
6. Trigger `Deploy Staging` via `workflow_dispatch`.
7. Verify deployment and health endpoint response on staging.

## Staging Deployment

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
- Fails fast with non-zero exit code on errors.
- In workflow mode, remote deployment runs only when required staging secrets exist.

## Production Deployment Entrypoint

Safety-first plan mode (default):

```bash
bash scripts/deploy-prod.sh --plan
```

Controlled apply mode (for approved CI gates only):

```bash
bash scripts/deploy-prod.sh \
  --apply \
  --prod-image your-registry/cloud-claw:release-tag \
  --env-file .env \
  --compose-file docker-compose.prod.yml
```

Notes:
- This is a controlled entrypoint, not a direct production SSH script.
- No root assumptions and no hardcoded host credentials.
- In GitHub Actions, production apply/rollback stays placeholder-only until required secrets and environment protections are configured.

## Healthcheck Usage

Basic:

```bash
bash scripts/healthcheck.sh --url http://127.0.0.1:3000/healthz
```

With retries:

```bash
bash scripts/healthcheck.sh \
  --url http://127.0.0.1:3000/healthz \
  --retries 15 \
  --interval 2 \
  --timeout 5
```

Exit codes:
- `0`: healthy
- `1`: unhealthy after retries
- `2`: invalid arguments
- `127`: missing required command

## Rollback Current Capability Boundary

Plan or apply rollback with explicit image:

```bash
bash scripts/rollback.sh --target-image your-registry/cloud-claw:previous-tag
```

Apply rollback:

```bash
bash scripts/rollback.sh --target-image your-registry/cloud-claw:previous-tag --apply
```

Rollback via metadata file:

```bash
bash scripts/rollback.sh --record-file infra/releases/latest.env --apply
```

Metadata format example:

```bash
PREVIOUS_PROD_IMAGE=your-registry/cloud-claw:previous-tag
```

Current boundary:
- Full automatic rollback is not complete in Phase 4.
- CI/CD must persist release history metadata for reliable one-click rollback.

## Known Limitations

- `deploy-prod.sh` is intentionally guarded and not a full production release pipeline.
- `rollback.sh` depends on explicit target image or external release metadata.
- Current app service is a minimal runtime skeleton, not final business integration.
- `deploy-staging.yml` remote deployment is skipped when required secrets are missing.
- `deploy-prod.yml` requires GitHub `production` environment reviewer rules to enforce real human approval.
- Required secrets are documented in `docs/SECRETS_REQUIRED.md`.

## Troubleshooting (Staging)

- Symptom: remote deploy step is skipped
  - Check required staging secrets are configured and non-empty.
- Symptom: SSH connection fails
  - Check `STAGING_HOST`, `STAGING_SSH_USER`, key format, and optional `STAGING_SSH_PORT`.
  - Check server firewall and inbound SSH policy.
- Symptom: docker command denied on server
  - Ensure deploy user has permissions to run docker/compose.
- Symptom: healthcheck fails after deployment
  - Check app logs on staging server.
  - Verify `STAGING_HEALTHCHECK_URL` and service port mapping.
  - Validate remote `.env` content from `STAGING_ENV_FILE`.

## How To Verify Staging Is Really Deployed

1. In GitHub Actions, confirm `staging-remote-deploy` job ran (not skipped) and completed.
2. Confirm remote deploy step executed `scripts/deploy-staging.sh` through SSH.
3. Validate staging endpoint returns healthy response.
4. Optionally SSH to staging server and run:
   - `docker compose -f <compose-file> ps` in `STAGING_APP_DIR`
   - confirm containers were recreated/updated for the current run.
