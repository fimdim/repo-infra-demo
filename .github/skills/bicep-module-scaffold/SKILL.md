---
name: bicep-module-scaffold
description: "Scaffold a new Bicep module with parameters, resources, outputs, and documentation following project conventions. USE FOR: create module, new module, scaffold module, add module, generate bicep module. DO NOT USE FOR: adding a resource to the existing core-infrastructure module (use the add-resource prompt instead)."
---

# Bicep Module Scaffold

## Purpose

Generate a new, self-contained Bicep module that follows this project's established patterns, naming conventions, and security defaults. The module is ready to be wired into `main.bicep`.

## When to use

- When the new resources are logically separate from the existing `core-infrastructure` module (e.g., networking, databases, messaging).
- When you want a reusable module that can be shared across multiple deployments.

## Project conventions to follow

| Convention | Detail |
|---|---|
| Module location | `infra/modules/<module-name>.bicep` |
| Parameter style | All params have `@description()`. Use `@allowed`, `@minValue`, `@maxValue` where appropriate. |
| Tags | Accept a `tags object` parameter and apply it to every resource. |
| Location | Accept a `location string` parameter; never hard-code a region. |
| Naming | Resources follow `<abbreviation>-infra-demo-{env}` pattern. |
| Security | Managed identities over keys, HTTPS enforced, TLS 1.2 minimum, `@secure()` on sensitive outputs. |
| API versions | Use the latest stable API version for each resource type. |
| Outputs | Expose resource ID, name, and any important endpoints or connection strings. |

## Steps

1. **Determine module scope** — Ask the user what resources the module should contain.
2. **Create the module file** at `infra/modules/<module-name>.bicep`:
   - Standard header comment block describing the module's purpose.
   - Parameters section with descriptions.
   - Resources section with tags, location, and security defaults.
   - Outputs section with `@description()` decorators.
3. **Wire into main.bicep** — Add a `module` reference in `infra/main.bicep` passing required parameters.
4. **Update main.bicepparam** — Add parameter values for any new parameters.
5. **Surface outputs** — Re-export important module outputs from `main.bicep`.
6. **Validate** — Run `az bicep build --file infra/main.bicep` to verify no compile errors.

## Module template

```bicep
// ==========================================
// <Module Name> Module
// ==========================================
// Deploys:
// - <Resource 1>
// - <Resource 2>
// ==========================================

@description('The Azure region for all resources')
param location string

@description('Tags to apply to all resources')
param tags object

// ... additional parameters ...

// ==========================================
// Resources
// ==========================================

// resource definitions here

// ==========================================
// Outputs
// ==========================================

// output definitions here
```

## Related

- **add-resource** prompt — if you're adding a resource to the _existing_ `core-infrastructure` module instead of creating a new module.
- **bicep-whatif** skill — preview the new module's deployment impact.
- Use the **Bicep Agent** (`@[custom] Bicep Agent`) for guided module creation.
