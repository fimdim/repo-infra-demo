---
applyTo: '**/*.bicep,**/*.bicepparam'
---

# Bicep File Instructions

These rules are automatically applied when creating or editing `.bicep` or `.bicepparam` files.

## Template structure

Every Bicep file must follow this section order, separated by comment banners:

```
// Parameters
// Variables (if needed)
// Resources
// Outputs
```

Use this banner style for section headers:

```bicep
// ==========================================
// Section Name
// ==========================================
```

## Parameters

- Every parameter must have a `@description()` decorator.
- Use `@allowed()` for enumerated values (e.g., SKU names, environment names).
- Use `@minValue()` / `@maxValue()` for numeric ranges.
- Use `@secure()` for secrets — never accept secrets as plain-text parameters.
- Provide sensible defaults where possible.
- Accept `location string` and `tags object` in every module.

## Resources

- Use the **latest stable** API version (not preview).
- Reference resources by symbolic name for implicit dependencies — do not add explicit `dependsOn` unless there is no implicit link.
- Apply the `tags` parameter to every resource.
- Never hard-code region, resource names, or SKUs — parameterize them.
- Follow the project naming convention: `<abbreviation>-infra-demo-<env>`.

## Outputs

- Every output must have a `@description()` decorator.
- Always output the resource ID.
- Output endpoints and URLs where applicable.
- Mark sensitive values (keys, connection strings) with `@secure()`.

## Security defaults for common resource types

| Setting | Required value |
|---|---|
| `httpsOnly` | `true` |
| `minTlsVersion` | `'1.2'` |
| `ftpsState` | `'FtpsOnly'` or `'Disabled'` |
| `identity.type` | `'SystemAssigned'` (or `'UserAssigned'` with justification) |
| `publicNetworkAccessForIngestion` | `'Enabled'` (restrict in prod) |

## Parameter files (`.bicepparam`)

- Must start with `using './main.bicep'` (or the relative path to the template).
- Group parameters into named sections with comment banners.
- One parameter file per environment (e.g., `main.bicepparam` for dev, `staging.bicepparam`, `prod.bicepparam`).
