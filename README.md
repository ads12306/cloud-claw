# Cloud Claw

Cloud Claw is an OpenClaw-oriented backend service scaffold with staged deployment separation.

## Current Stage

This repository is currently in Phase 3 (GitHub Actions baseline).
The current `app/` service is still a minimal runtime skeleton for workflow validation and does not represent formal business integration.

## Standard Layout

- `app/` application source and container build context
- `infra/` deployment environment metadata and future IaC artifacts
- `scripts/` deployment and operations scripts
- `docs/` architecture and operational documentation

## Quick Start (Phase 3)

1. Copy `.env.example` to `.env` and fill non-secret values.
2. Start staging stack:
   - `docker compose -f docker-compose.staging.yml --env-file .env up -d --build`
3. Deploy staging through script:
   - `bash scripts/deploy-staging.sh --build`
4. Validate health manually:
   - `bash scripts/healthcheck.sh --url http://127.0.0.1:3000/healthz`
5. Production entrypoint (safe plan mode by default):
   - `bash scripts/deploy-prod.sh --plan`
6. Rollback entrypoint (plan mode unless `--apply`):
   - `bash scripts/rollback.sh --target-image cloud-claw:prod-latest`

## Notes

- No real secrets are stored in repo.
- Production direct SSH/manual edits are out of scope by policy.
- Production deployment script is a controlled placeholder for future CI/CD gates.
- Rollback is a minimal safe baseline and requires release metadata for full automation.
- CI workflow runs on pull requests and validates shell scripts plus compose configs.
- Staging workflow supports push on main/master and workflow dispatch, with local demo deploy and remote placeholder.
- Production workflow is workflow-dispatch only and uses GitHub `production` environment as manual approval gate structure.
- Architecture reference: `docs/ARCHITECTURE.md`.
- Runbook reference: `docs/RUNBOOK.md`.
- Secrets reference: `docs/SECRETS_REQUIRED.md`.
