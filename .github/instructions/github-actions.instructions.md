---
applyTo: '.github/workflows/*.yml'
---

# GitHub Actions Workflow Instructions

These rules are automatically applied when creating or editing workflow files.

## Authentication

- Use **OIDC federated credentials** (`azure/login@v2` with `client-id`, `tenant-id`, `subscription-id`) for Azure authentication.
- Never store service principal secrets in repository secrets.
- Set explicit `permissions` at the workflow or job level — always include `id-token: write` and `contents: read`.

## Workflow structure

- **Validate job** runs on every push and PR to `main` that touches `infra/**`:
  1. Checkout code.
  2. Azure login.
  3. Ensure resource group exists.
  4. `az deployment group validate` to catch template errors.
  5. `az deployment group what-if` to preview changes.
- **Deploy job** runs only on pushes to `main` (not PRs), requires the validate job, and targets a GitHub environment with protection rules.

## Naming & conventions

- Workflow file: `deploy-infra.yml`.
- Use `env:` block for shared values (`DEPLOYMENT_LOCATION`, `RESOURCE_GROUP`).
- Resource group follows `rg-infra-demo-<env>` pattern.
- Deployment name includes the run number: `infra-deploy-${{ github.run_number }}`.

## Path filters

Trigger only on changes to infrastructure or the workflow itself:

```yaml
paths:
  - 'infra/**'
  - '.github/workflows/deploy-infra.yml'
```

## Multi-environment deployments

When adding new environments:

1. Add a new deploy job with `environment: <env>` and the corresponding parameters file.
2. Use separate resource group and location env vars.
3. Require the previous environment's deploy job with `needs:`.
4. Add required reviewers in GitHub environment protection rules for staging and production.

## Best practices

- Pin official actions to major versions (e.g., `actions/checkout@v4`).
- Pin community actions to full commit SHAs.
- Set `timeout-minutes` on long-running jobs.
- Never echo or log secrets.
- Keep workflows idempotent — safe to re-run without side effects.
