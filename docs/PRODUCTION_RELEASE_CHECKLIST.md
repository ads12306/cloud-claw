# Production Release Checklist

## Scope

This checklist is for controlled production release under manual approval gate.
It does not add automatic release behavior.

## Plan-Stage Checks (Before Running `operation=plan`)

- Confirm release candidate has passed staging validation.
- Confirm target image tag is known and traceable.
- Confirm rollout owner and rollback owner are assigned.
- Confirm current production health baseline is normal.

## Apply-Stage Checks (Before Running `operation=apply`)

- Manual confirmation required: required reviewers are configured and available.
- Manual confirmation required: target image tag is final and immutable.
- Manual confirmation required: rollback image/tag is identified.
- Required production secrets are present and non-empty.
- Production host deploy user and permissions are verified.
- No active incident blocks release window.

## Apply Post-Verification

- Confirm GitHub workflow completed all gated steps.
- Confirm health endpoint is healthy.
- Confirm key business smoke paths pass.
- Confirm `docker compose ps` shows expected running containers.
- Confirm logs have no blocking startup/runtime errors.
- Record release metadata for rollback traceability.

## Rollback Trigger Conditions

Trigger rollback when one or more conditions are true:
- Healthcheck fails after apply and does not recover.
- Critical business path fails smoke tests.
- Error rate/latency regresses beyond release threshold.
- Incident triage links production issue to current release.

## Rollback Post-Verification

- Manual confirmation required: rollback image is the intended known-good version.
- Confirm rollback workflow completed and healthcheck is healthy.
- Confirm business smoke paths recovered.
- Confirm container/runtime state is stable.
- Record rollback reason, timeline, and follow-up owner.

## Mandatory Manual Confirmations

The following checkpoints must be explicitly confirmed by humans:
- Approving `production` environment gate.
- Validating `target_image` before apply.
- Validating `rollback_image` before rollback.
- Final go/no-go before apply.
- Final incident closure after rollback.

## Prohibited Actions

- Do not bypass production environment approval gate.
- Do not run apply without required production secrets.
- Do not treat plan output as deployment success.
- Do not hardcode production credentials in repository files.
- Do not enable automatic production release in current phase.
