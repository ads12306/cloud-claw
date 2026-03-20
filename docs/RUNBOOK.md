# Runbook

## Scope

This runbook defines Phase 2 operational scripts for local and CI-oriented workflows.
It does not authorize direct manual production server changes.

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
