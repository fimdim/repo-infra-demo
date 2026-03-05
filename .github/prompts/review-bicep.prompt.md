# Review Bicep Templates

Perform a comprehensive review of all Bicep templates in this project.

> **Recommended agent**: Use the **Bicep Agent** (`@[custom] Bicep Agent`) for this task.

## Review checklist

Evaluate every `.bicep` and `.bicepparam` file under `infra/` against the following criteria and report findings grouped by category.

### Security
- No hard-coded secrets, keys, or passwords.
- Sensitive outputs use the `@secure()` decorator.
- Managed identities preferred over connection strings or access keys.
- HTTPS enforced and minimum TLS version set to 1.2.
- FTPS state set to `FtpsOnly` or `Disabled`.
- `DisableLocalAuth` considered for applicable services.
- Public network access restricted where possible.

### Best practices
- Latest stable API versions used for all resource types.
- All parameters and outputs have `@description()` decorators.
- Parameters use `@allowed`, `@minValue`, `@maxValue`, `@minLength`, `@maxLength` constraints where appropriate.
- Resources apply the shared `tags` parameter.
- Symbolic names are clear and consistent.
- No unnecessary `dependsOn` — rely on implicit dependencies.

### Modularity
- Resources are logically grouped into modules.
- Modules are reusable and accept parameterized inputs.
- Outputs expose resource IDs and endpoints needed by consumers.

### Operational readiness
- Diagnostic settings route logs and metrics to Log Analytics.
- Health check paths configured for App Services.
- `alwaysOn` enabled where the SKU supports it.
- Retention periods are parameterized.

Present results as a list of **findings** (issue + severity + suggested fix) and **commendations** (things already done well).

After the review, use the **bicep-whatif** skill to confirm any suggested fixes don't introduce regressions.
