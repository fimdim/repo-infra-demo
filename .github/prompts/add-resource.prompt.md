# Add Azure Resource

Add a new Azure resource to this Bicep infrastructure project.

> **Recommended agent**: Use the **Bicep Agent** (`@[custom] Bicep Agent`) for this task.

## Instructions

1. **Read the existing templates** — Review [infra/main.bicep](../../infra/main.bicep) and [infra/modules/core-infrastructure.bicep](../../infra/modules/core-infrastructure.bicep) to understand the current structure, naming conventions, and tagging strategy.
2. **Add the resource** to [infra/modules/core-infrastructure.bicep](../../infra/modules/core-infrastructure.bicep):
   - Use the latest stable API version for the resource type.
   - Follow the existing naming convention: `<abbreviation>-infra-demo-{env}`.
   - Apply the `tags` parameter to the resource.
   - Wire up any dependencies to existing resources (e.g., connect to Log Analytics, App Insights, or the App Service).
3. **Expose parameters** — If the resource needs configurable properties, add parameters to both the module and [infra/main.bicep](../../infra/main.bicep) with `@description` decorators and sensible defaults.
4. **Add outputs** — Expose the resource ID and any important properties (endpoints, connection strings) as outputs in both the module and [infra/main.bicep](../../infra/main.bicep).
5. **Update the parameters file** — Add default values for new parameters in [infra/main.bicepparam](../../infra/main.bicepparam).
6. **Security** — Use managed identities over keys, enforce HTTPS/TLS 1.2, and never hard-code secrets. Mark sensitive outputs with `@secure()`.
7. **Validate** — Run `az bicep build --file infra/main.bicep` to confirm the template compiles.
8. **Preview** — Use the **bicep-whatif** skill to preview the deployment impact.

## Resource to add

Describe the Azure resource you want to add (e.g., "Azure Key Vault", "Azure SQL Database", "Storage Account").
