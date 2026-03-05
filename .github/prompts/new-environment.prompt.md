# Create New Environment Configuration

Set up a new deployment environment for this infrastructure project.

> **Recommended agents**: Use the **Bicep Agent** (`@[custom] Bicep Agent`) for template changes, or the **DevOps CI/CD Agent** (`@[custom] DevOps CI/CD Agent`) for workflow updates.

## Instructions

1. **Read current configuration** — Review [infra/main.bicep](../../infra/main.bicep) and [infra/main.bicepparam](../../infra/main.bicepparam) to understand existing parameters, allowed values, and naming patterns.
2. **Update allowed environments** — Add the new environment name to the `@allowed` list on the `environment` parameter in [infra/main.bicep](../../infra/main.bicep).
3. **Create a new parameters file** — Create `infra/<env>.bicepparam` following the same `using './main.bicep'` pattern. Adjust:
   - Resource names to include the new environment suffix (e.g., `asp-infra-demo-<env>`).
   - SKU selections appropriate for the environment (e.g., `F1` for dev, `S1` or `P1v3` for prod).
   - Log retention period (longer for production).
   - Region if it differs from dev.
4. **Update deploy scripts** — Ensure [scripts/deploy.ps1](../../scripts/deploy.ps1) and [scripts/deploy.sh](../../scripts/deploy.sh) accept the new environment in their `ValidateSet` / allowed values.
5. **Update CI/CD workflow** — If `.github/workflows/deploy-infra.yml` exists, add a deployment job or environment entry for the new environment with appropriate protection rules.
6. **Document** — Add the new environment to the README and ARCHITECTURE docs if applicable.
7. **Preview** — Use the **bicep-whatif** skill to verify the new environment deploys correctly.

## Environment to create

Specify the environment name and any special requirements (e.g., "staging — same region as dev, B1 SKU, 90-day retention").
