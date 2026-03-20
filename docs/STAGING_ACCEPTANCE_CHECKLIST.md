# Staging Acceptance Checklist

## Scope

Use this checklist for every staging validation cycle.
It is designed as a reusable checklist, not a one-time migration note.

## GitHub-Side Acceptance

- `Deploy Staging` can be triggered via `workflow_dispatch`.
- Missing required secrets causes explicit remote deploy skip message.
- With required secrets configured, remote deploy steps run end-to-end.
- Workflow logs clearly show failure stage and context.
- Secrets are never printed as plaintext in logs.

## Server-Side Acceptance

- Staging server is reachable over SSH from GitHub Actions.
- Deploy user is non-root and has minimum required permissions.
- `STAGING_APP_DIR` is writable by deploy user.
- Docker and Docker Compose are usable by deploy user.
- Repository files are updated on each deployment run.

## Application-Side Acceptance

- `scripts/deploy-staging.sh` completes remotely without manual intervention.
- Health endpoint returns success after deployment.
- Container status is healthy in `docker compose ps`.
- Startup logs show no blocking runtime errors.

## Regression Checks

- CI still validates shell syntax and compose config.
- Local staging demo path is still runnable.
- Staging deploy script parameter compatibility is preserved.
- Production workflow remains gated and manual-dispatch only.

## Acceptance Pass Criteria

All items below must be true to mark a staging cycle as passed:
- GitHub-side acceptance checks pass.
- Server-side acceptance checks pass.
- Application-side acceptance checks pass.
- No unresolved blocker in regression checks.

## Known Non-Goals In This Phase

- No automatic production release scheduling.
- No bypass of production approval gate.
- No advanced release orchestration (for example canary automation) in this phase.
