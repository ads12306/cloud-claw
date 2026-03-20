# Secrets Required For Real Deployments

## Purpose

This document lists secrets needed to move from safe local/demo workflows to real staging/production delivery.
No real values are stored in repository files.

## Required Secrets

### Staging

- `STAGING_DEPLOY_HOST` (required)
  - Purpose: target host or endpoint used by controlled staging deployment workflow.
- `STAGING_DEPLOY_USER` (required)
  - Purpose: remote identity for staging deployment actions.
- `STAGING_DEPLOY_SSH_KEY` (required)
  - Purpose: private key for authenticated controlled staging access.
- `STAGING_ENV_FILE_B64` (required)
  - Purpose: base64-encoded environment configuration injected at deploy time.
- `STAGING_IMAGE_REGISTRY` (required)
  - Purpose: container registry for staging images.

### Production

- `PROD_DEPLOY_HOST` (required)
  - Purpose: target host or endpoint used by controlled production deployment workflow.
- `PROD_DEPLOY_USER` (required)
  - Purpose: remote identity for production deployment actions.
- `PROD_DEPLOY_SSH_KEY` (required)
  - Purpose: private key for authenticated controlled production access.
- `PROD_ENV_FILE_B64` (required)
  - Purpose: base64-encoded production environment variables injected at runtime.
- `PROD_IMAGE_REGISTRY` (required)
  - Purpose: container registry for production images.

## Optional Secrets

- `STAGING_HEALTHCHECK_TOKEN` (optional)
  - Purpose: token for protected staging health endpoints when anonymous checks are disabled.
- `PROD_HEALTHCHECK_TOKEN` (optional)
  - Purpose: token for protected production health endpoints.
- `NOTIFICATION_WEBHOOK_URL` (optional)
  - Purpose: send deployment status notifications (chat/incident tools).
- `REGISTRY_PULL_TOKEN` (optional)
  - Purpose: authenticate private image pulls if target runtime is not pre-authenticated.

## Why Secrets Are Not Hardcoded

- Hardcoding secrets in repository files is a high-risk leak vector.
- PR-based workflows need reviewable, non-sensitive code only.
- GitHub Secrets and protected Environments provide controlled access and auditability.
- Staging and production require strict separation to reduce blast radius and accidental misuse.
