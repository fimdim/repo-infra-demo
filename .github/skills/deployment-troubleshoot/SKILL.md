---
name: deployment-troubleshoot
description: "Diagnose and fix failed Azure Bicep deployments by analysing error codes, deployment logs, and common failure patterns. USE FOR: deployment failed, error code, fix deployment, debug bicep, troubleshoot deploy, deployment error, provisioning failed, template validation error, resource conflict. DO NOT USE FOR: application runtime issues (use azure-diagnostics), cost questions (use azure-cost-optimization)."
---

# Deployment Troubleshoot

## Purpose

Quickly diagnose why a Bicep deployment failed and provide an actionable fix. This skill knows the most common Azure deployment error patterns and how to resolve them for this project's resource types (App Service, App Service Plan, Application Insights, Log Analytics).

## When to use

- A deployment command returned an error.
- The user pastes an error message or error code.
- A what-if succeeded but the actual deployment failed.

## Diagnostic steps

1. **Collect the error** — Ask the user for the error message, or run:
   ```
   az deployment group show \
     --resource-group rg-infra-demo-<env> \
     --name <deployment-name> \
     --query "properties.error" \
     --output json
   ```

2. **Identify the error code** — Match against the common failures table below.

3. **Check deployment operations** for detailed per-resource errors:
   ```
   az deployment operation group list \
     --resource-group rg-infra-demo-<env> \
     --name <deployment-name> \
     --query "[?properties.provisioningState=='Failed']" \
     --output table
   ```

4. **Apply the fix** from the table and re-validate with what-if before re-deploying.

## Common failure patterns

| Error Code | Cause | Fix |
|---|---|---|
| `InvalidTemplate` | Syntax or semantic error in Bicep | Run `az bicep build --file infra/main.bicep` and fix reported issues |
| `ResourceGroupNotFound` | Target resource group doesn't exist | Create it: `az group create --name rg-infra-demo-<env> --location <region>` |
| `Conflict` / `ResourceExists` | Resource name already taken (globally unique names) | Change the `appServiceName` parameter to a unique value |
| `SkuNotAvailable` | Selected SKU not available in the region | Check available SKUs: `az appservice list-locations --sku <sku>` |
| `QuotaExceeded` | Subscription quota reached | Request a quota increase or use a smaller SKU |
| `AuthorizationFailed` | Insufficient permissions | Ensure the deploying identity has Contributor on the resource group |
| `LinkedAuthorizationFailed` | Cross-resource permission issue | Check RBAC on linked resources (e.g., Log Analytics workspace) |
| `DeploymentActive` | A deployment is already running | Wait for the in-progress deployment to finish, then retry |
| `InvalidApiVersionParameter` | API version not supported | Update the API version in the Bicep resource declaration |
| `MissingSubscriptionRegistration` | Resource provider not registered | Run `az provider register --namespace Microsoft.<Provider>` |

## After fixing

1. Run `az bicep build --file infra/main.bicep` to validate the template compiles.
2. Use the **bicep-whatif** skill to preview the fix.
3. Re-deploy.

## Related

- **bicep-whatif** skill — preview changes after applying a fix.
- **review-bicep** prompt — audit templates to prevent future failures.
- Use the **Bicep Agent** (`@[custom] Bicep Agent`) or **DevOps CI/CD Agent** (`@[custom] DevOps CI/CD Agent`) for guided troubleshooting.
