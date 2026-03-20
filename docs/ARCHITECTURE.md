# Architecture Overview

## Context

As of 2026-03-20, `D:\Projects\cloud-claw` had no existing source files. This phase establishes a safe baseline for incremental DevOps evolution without introducing production risk.

## Current Stage Architecture Summary

- Codex responsibility:
  - evolve repository structure, scripts, and workflows through PR-based increments.
  - keep staging and production boundaries explicit.
- GitHub Actions responsibility:
  - run CI checks on pull requests.
  - execute staging deployment workflow with secrets-gated remote path.
  - keep production workflow as controlled placeholder until next phase.
- Environment status:
  - staging is real-integrated through controlled SSH + script execution.
  - production remains approval-oriented placeholder and is not real-release-connected.

## Top-Level Structure

- `app/`: backend runtime code and Docker build context.
- `infra/`: deployment descriptors and future IaC modules.
- `scripts/`: operational scripts (deploy, rollback, healthcheck) used by local and CI workflows.
- `docs/`: architecture and runbook documentation.

## Environment Strategy

- `staging`: continuous integration target for automated verification.
- `production`: protected environment with manual approval gates in CI/CD (later phases).

## Deployment Strategy (Planned)

- Containerized delivery via Docker image tags.
- Deployment orchestration through CI/CD only.
- Rollback by switching traffic or service tag to previous known-good image.

## Deployment Flow (Phase 2 Baseline)

1. `scripts/deploy-staging.sh`
   - Local/CI-friendly staging deployment via Docker Compose.
   - Optional image build (`--build`) and post-deploy health verification.
2. `scripts/deploy-prod.sh`
   - Safety-first production entrypoint.
   - Defaults to `--plan` mode and only applies with explicit `--apply`.
   - Designed for protected CI/CD environments, not direct server SSH workflow.
3. `scripts/rollback.sh`
   - Minimal rollback path through `PROD_IMAGE` override.
   - Can read `PREVIOUS_PROD_IMAGE` from release metadata file when provided.
   - Full automatic rollback depends on future CI release history persistence.
4. `scripts/healthcheck.sh`
   - Shared health probe utility with retry and interval controls.
   - Returns CI-friendly exit codes for pass/fail gating.

## CI/CD Flow (Phase 3 Baseline)

1. `.github/workflows/ci.yml`
   - Trigger: pull requests.
   - Performs shell syntax checks and docker compose configuration validation.
   - Avoids fake advanced test stages while app remains minimal skeleton.
2. `.github/workflows/deploy-staging.yml`
   - Trigger: push to `main` or `master`, and `workflow_dispatch`.
   - Runs local demonstration deployment through `scripts/deploy-staging.sh`.
   - Includes remote deployment placeholder steps gated by staging secrets.
3. `.github/workflows/deploy-prod.yml`
   - Trigger: `workflow_dispatch` only.
   - Uses `environment: production` as manual approval structure hook.
   - Supports `plan/apply/rollback` dispatch inputs.
   - Keeps apply/rollback as guarded placeholders until secrets and protected environment rules are fully configured.

## Staging Delivery Chain (Phase 4)

1. GitHub Actions `deploy-staging.yml` starts on `push` (main/master) or manual dispatch.
2. Local validation/demo step verifies scripts and compose integrity.
3. Secrets-gated remote path checks required staging secrets.
4. If ready, workflow:
   - opens SSH session with least-privileged deploy user,
   - syncs repository files to `STAGING_APP_DIR`,
   - writes runtime `.env` from secret payload,
   - executes `scripts/deploy-staging.sh` on staging host.
5. If secrets are missing, workflow explicitly reports skip and does not claim successful remote deployment.

## Why Staging First

- Staging reduces blast radius while validating deployment automation and permissions.
- SSH/user/host hardening can be tested in lower-risk environment.
- Rollback and observability refinements can be validated before production enablement.
- Production remains protected until staging evidence is stable.

## Production Status In Current Phase

- Production workflow remains a controlled placeholder entrypoint.
- No real production remote deployment is enabled in this phase.
- Approval and secrets wiring are documented but intentionally not activated for real release execution.

## Security Baselines

- Secrets are injected via environment variables or platform secret managers.
- `.env.example` contains placeholders only.
- No direct production server edits as standard workflow.
- Real staging/production deployment requires GitHub Secrets and protected environments (see `docs/SECRETS_REQUIRED.md`).

## Observability Baselines (Planned)

- Liveness endpoint: `/healthz`.
- Readiness endpoint: `/readyz`.
- Structured JSON logs.
- Basic request/error metrics.
