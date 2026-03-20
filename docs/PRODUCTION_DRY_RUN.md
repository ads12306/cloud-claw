# Production Dry Run Guide

## Purpose

This guide describes how to rehearse production release operations without performing a real apply.

## Execute A Production Plan Rehearsal

1. Open GitHub Actions and trigger `Deploy Production`.
2. Set `operation=plan`.
3. Keep `target_image` empty or set an example traceable tag for planning context.
4. Run workflow and review `Plan Production Operation` output.

Expected result:
- Workflow completes preflight and plan steps.
- No production container changes are applied.

## Validate Approval Gate Effectiveness

1. Ensure workflow job uses `environment: production`.
2. In repository settings, confirm `production` environment has required reviewers.
3. Trigger `operation=apply` (test run only if policy allows) and verify approval is requested before execution.

Expected result:
- Apply path does not continue until reviewer approval is granted.

## Validate Secrets Completeness

1. Trigger workflow with `operation=apply` or `operation=rollback`.
2. Confirm `Validate Required Production Inputs` step behavior.

Expected result:
- Missing required secrets cause explicit rejection.
- Workflow does not fake success and does not proceed to apply/rollback execution.

## Perform Pre-Launch Checks Without Real Release

Use this sequence:
1. `operation=plan` in workflow.
2. Review release checklist in `docs/PRODUCTION_RELEASE_CHECKLIST.md`.
3. Verify production secrets presence (without exposing values).
4. Verify rollback image availability and ownership assignment.
5. Verify monitoring/dashboard readiness for release window.

## Current Known Boundaries

- No automatic production release scheduling.
- No blue/green rollout automation in current phase.
- No canary release automation in current phase.
- Rollback remains image-level and depends on known-good image history.
