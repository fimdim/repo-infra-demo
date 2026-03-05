# Project Instructions

## Overview

This is an Azure Infrastructure as Code (IaC) project using **Bicep**. It deploys a web application stack (Log Analytics, Application Insights, App Service Plan, App Service) to an existing Azure resource group.

## Repository layout

```
infra/
  main.bicep              # Entry-point orchestration template
  main.bicepparam         # Default parameter values (dev environment)
  modules/
    core-infrastructure.bicep  # All current resources
scripts/
  deploy.ps1              # PowerShell deployment script
  deploy.sh               # Bash deployment script
.github/
  workflows/
    deploy-infra.yml      # CI/CD: validate → what-if → deploy
  instructions/
    bicep.instructions.md         # Bicep-specific rules (auto-applied to *.bicep)
    github-actions.instructions.md # Workflow rules (auto-applied to *.yml)
  agents/
    bicep.agent.md                # Bicep IaC agent
    devops-cicd.agent.md          # DevOps CI/CD agent
  skills/
    bicep-whatif/                  # Preview deployment changes
    bicep-module-scaffold/        # Scaffold a new Bicep module
    deployment-troubleshoot/      # Diagnose failed deployments
  prompts/
    add-resource.prompt.md        # Add a resource to the project
    review-bicep.prompt.md        # Review all Bicep templates
    new-environment.prompt.md     # Set up a new environment
```

## Deployment model

- **Scope**: Resource-group level (`az deployment group create`).
- **Target resource group**: `rg-infra-demo-{env}` (e.g., `rg-infra-demo-dev`).
- **Default region**: `centralus`.
- **CI/CD**: GitHub Actions with OIDC federated credentials — no stored service principal secrets.

## Naming conventions

All Azure resources follow the format `<abbreviation>-infra-demo-<environment>`:

| Resource | Prefix | Example |
|---|---|---|
| Resource Group | `rg-` | `rg-infra-demo-dev` |
| Log Analytics Workspace | `log-` | `log-infra-demo-dev` |
| Application Insights | `appi-` | `appi-infra-demo-dev` |
| App Service Plan | `asp-` | `asp-infra-demo-dev` |
| App Service | `app-` | `app-infra-demo-dev` |

When adding new resource types, use the [Azure abbreviation reference](https://learn.microsoft.com/azure/cloud-adoption-framework/ready/azure-best-practices/resource-abbreviations) for the prefix.

## Tags

Every resource must include the `tags` parameter. Default tags:

```bicep
{
  Environment: '<env>'
  ManagedBy: 'Bicep'
  Project: 'InfraDemo'
}
```

## Environments

Allowed values: `dev`, `staging`, `prod`. Each environment uses its own parameter file and resource group.

## Before committing changes

1. Run `az bicep build --file infra/main.bicep` to catch compile errors.
2. Run `az deployment group what-if` to preview the impact (use the **bicep-whatif** skill).
3. Update `CHANGELOG.md` with the change under an `[Unreleased]` section.

## Scoped rules

Bicep and GitHub Actions files have dedicated instruction files that are applied automatically — see `.github/instructions/`. Do not duplicate those rules here.
