# Production Release Checklist

## Scope

This checklist covers controlled production release execution through GitHub Actions gate.
It does not enable automatic production release scheduling.

## Pre-Release Checks

- Production environment `required reviewers` are configured.
- Required production secrets are configured and rotated if needed.
- Target image tag is immutable and traceable.
- Staging validation has passed for the same release candidate.
- Rollback image is identified and available.
- Incident owner/on-call contact is known before apply.

## Release Steps

1. Trigger `Deploy Production` workflow manually.
2. Select operation:
   - `plan` for preview
   - `apply` for release
3. For `apply`, provide `target_image`.
4. Approve GitHub `production` environment gate.
5. Monitor workflow step outputs until completion.

## Post-Release Verification

- Healthcheck endpoint is healthy.
- Key business smoke tests pass.
- `docker compose ps` on production host shows expected services up.
- Recent logs have no blocking startup/runtime errors.
- Release metadata is recorded for rollback traceability.

## Rollback Conditions

Rollback should be considered when one or more conditions occur:
- Healthcheck fails consistently after apply.
- Critical business path fails smoke tests.
- Error rate/latency materially regresses.
- Production incidents are linked to current release.

## Rollback Steps

1. Trigger `Deploy Production` with `operation=rollback`.
2. Provide explicit `rollback_image`.
3. Approve production gate.
4. Verify health and smoke paths post-rollback.
5. Capture incident and rollback notes for follow-up.

## Prohibited Actions

- Do not bypass environment approval gate.
- Do not run apply without required production secrets.
- Do not hardcode production credentials in repository files.
- Do not treat plan output as deployment success.
- Do not trigger automatic production releases in current phase.
