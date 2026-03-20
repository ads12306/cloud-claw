# Runbook

## Scope

This runbook defines Phase 3 operational scripts and CI workflow boundaries.
It does not authorize direct manual production server changes.

## CI Workflow Triggers

- `ci.yml`
  - Trigger: `pull_request`
  - Purpose: validate shell syntax and docker compose config only.
- `deploy-staging.yml`
  - Trigger: `push` to `main`/`master`, `workflow_dispatch`
  - Purpose: run local staging deploy demo and keep remote deployment as secrets-gated placeholder.
- `deploy-prod.yml`
  - Trigger: `workflow_dispatch` only
  - Purpose: controlled production entrypoint with environment approval structure.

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
- Full automatic rollback is not complete in Phase 2.
- CI/CD must persist release history metadata for reliable one-click rollback.

## Known Limitations

- `deploy-prod.sh` is intentionally guarded and not a full production release pipeline.
- `rollback.sh` depends on explicit target image or external release metadata.
- Current app service is a minimal runtime skeleton, not final business integration.
- `deploy-staging.yml` remote deployment path is placeholder until staging secrets are configured.
- `deploy-prod.yml` requires GitHub `production` environment reviewer rules to enforce real human approval.
- Required secrets are documented in `docs/SECRETS_REQUIRED.md`.
