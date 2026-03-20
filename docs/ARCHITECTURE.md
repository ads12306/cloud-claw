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

## Security Baselines

- Secrets are injected via environment variables or platform secret managers.
- `.env.example` contains placeholders only.
- No direct production server edits as standard workflow.

## Observability Baselines (Planned)

- Liveness endpoint: `/healthz`.
- Readiness endpoint: `/readyz`.
- Structured JSON logs.
- Basic request/error metrics.