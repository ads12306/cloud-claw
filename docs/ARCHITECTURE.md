# Architecture Overview

## Context

As of 2026-03-20, `D:\Projects\cloud-claw` had no existing source files. This phase establishes a safe baseline for incremental DevOps evolution without introducing production risk.

## Top-Level Structure

- `app/`: backend runtime code and Docker build context.
- `infra/`: deployment descriptors and future IaC modules.
- `scripts/`: operational scripts (deploy, rollback, healthcheck) to be added in later phases.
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

## Security Baselines

- Secrets are injected via environment variables or platform secret managers.
- `.env.example` contains placeholders only.
- No direct production server edits as standard workflow.

## Observability Baselines (Planned)

- Liveness endpoint: `/healthz`.
- Readiness endpoint: `/readyz`.
- Structured JSON logs.
- Basic request/error metrics.
