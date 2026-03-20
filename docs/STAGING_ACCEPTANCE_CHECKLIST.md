# Staging Acceptance Checklist

## Scope

This checklist is for Phase 4 staging integration validation only.
Production real release is explicitly out of scope in this phase.

## GitHub-Side Acceptance

- `Deploy Staging` workflow can be triggered by `workflow_dispatch`.
- With missing required secrets:
  - remote deploy path is explicitly skipped.
  - workflow logs show which secret classes are missing.
- With required secrets configured:
  - remote deploy path executes SSH, rsync, env upload, and remote deploy script.
- Workflow logs are clear enough to identify failure stage quickly.
- No secrets are printed in plain text logs.

## Server-Side Acceptance

- Staging server is reachable from GitHub Actions runner over SSH.
- Deploy user is non-root and has minimum required permissions.
- `STAGING_APP_DIR` exists and is writable by deploy user.
- Docker engine and Docker Compose plugin are available to deploy user.
- Repository content is synced to `STAGING_APP_DIR` after workflow run.

## Application-Side Acceptance

- `scripts/deploy-staging.sh` completes on remote host without manual intervention.
- Health endpoint returns success after deployment.
- Container status is healthy in `docker compose ps`.
- Service logs show a clean startup (or explain known warnings).

## Regression Checks

- `ci.yml` still validates shell script syntax and compose configuration.
- Local staging demo path in workflow remains runnable.
- `scripts/deploy-staging.sh` parameter compatibility is preserved.
- No production workflow behavior was expanded to real deployment.

## Known Non-Goals In This Phase

- No real production deployment integration.
- No production secret wiring for actual release execution.
- No full automatic rollback orchestration beyond current safe baseline.
