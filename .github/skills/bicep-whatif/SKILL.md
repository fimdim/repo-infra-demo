---
name: bicep-whatif
description: "Run a what-if analysis on the Bicep deployment to preview changes before applying them. USE FOR: preview deployment, what-if, dry run, check changes, diff infrastructure, compare deployed vs template. DO NOT USE FOR: actual deployment (use azure-deploy), Bicep authoring or review."
---

# Bicep What-If Analysis

## Purpose

Preview the exact changes an Azure deployment would make **without** modifying any resources. This skill runs `az deployment group what-if` against the current templates and parameters, then summarises the results so you can confidently approve or reject a deployment.

## When to use

- Before deploying to any environment.
- After editing Bicep templates to verify the impact.
- To confirm a template change is safe (no unintended deletes or modifications).

## Prerequisites

- Azure CLI installed and authenticated (`az login`).
- An existing resource group matching the target environment (e.g., `rg-infra-demo-dev`).

## Steps

1. **Identify the target environment** — Ask the user or default to `dev`.
2. **Build the command** — Construct the what-if command using the project's file layout:

   ```
   az deployment group what-if \
     --resource-group rg-infra-demo-<env> \
     --template-file infra/main.bicep \
     --parameters infra/main.bicepparam
   ```

   If a per-environment `.bicepparam` file exists (e.g., `infra/staging.bicepparam`), use that instead.

3. **Run the command** in the terminal and capture output.
4. **Summarise results** — Group changes by category:
   - **Create** — New resources that will be added.
   - **Modify** — Existing resources that will be updated (list changed properties).
   - **Delete** — Resources that will be removed.
   - **No change** — Resources that are unchanged.
5. **Highlight risks** — Call out any deletions or security-relevant changes (e.g., disabling HTTPS, changing SKU, removing managed identity).
6. **Recommend action** — State whether the deployment looks safe to proceed.

## Example output summary

```
What-If Summary for rg-infra-demo-dev
──────────────────────────────────────
✚ Create   : 0 resources
~ Modify   : 2 resources
  - app-infra-demo-dev: siteConfig.alwaysOn false → true
  - asp-infra-demo-dev: sku.name F1 → B1
- Delete   : 0 resources
= No change: 2 resources

⚠ SKU change detected — costs will increase from Free to Basic tier.
✅ No destructive changes. Safe to deploy.
```

## Related

- **deployment-troubleshoot** skill — if the subsequent deployment fails, use this to diagnose the error.
- **review-bicep** prompt — review templates before running what-if.
- Use the **Bicep Agent** (`@[custom] Bicep Agent`) for guided what-if analysis.
