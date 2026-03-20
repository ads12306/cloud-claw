# Cloud Claw

Cloud Claw is an OpenClaw-oriented backend service scaffold with staged deployment separation.

## Current Stage

This repository is currently in Phase 1 (repository normalization). Existing codebase was empty at `D:\Projects\cloud-claw`, so the project starts from a minimal non-destructive scaffold.
The current `app/` service is only a Phase 1 minimal runtime skeleton for workflow validation and does not represent formal business integration.

## Standard Layout

- `app/` application source and container build context
- `infra/` deployment environment metadata and future IaC artifacts
- `scripts/` deployment and operations scripts (added in later phases)
- `docs/` architecture and operational documentation

## Quick Start (Phase 1)

1. Copy `.env.example` to `.env` and fill non-secret values.
2. Start staging stack:
   - `docker compose -f docker-compose.staging.yml --env-file .env up -d --build`
3. Start production-like stack locally:
   - `docker compose -f docker-compose.prod.yml --env-file .env up -d --build`

## Notes

- No real secrets are stored in repo.
- Production direct SSH/manual edits are out of scope by policy.
- CI/CD and rollback automation will be introduced in later phases.
- Architecture reference: `docs/ARCHITECTURE.md`.
