# Azure Infrastructure - Bicep Template

This repository contains Azure infrastructure as code (IaC) using Bicep for deploying a complete web application infrastructure.

## 📋 Infrastructure Components

This template deploys the following Azure resources into an existing resource group:

- **Log Analytics Workspace** - Centralized logging and monitoring data collection
- **Application Insights** - Application performance monitoring (APM) and analytics
- **App Service Plan** - Hosting plan for web applications
- **App Service (Web App)** - Web application hosting with managed infrastructure

### Note on "Azure SRE Agent"

**Azure SRE Agent** is not a standard Azure resource type. If you need monitoring agents, consider:

- **Azure Monitor Agent (AMA)** - For VM-level monitoring (deployed separately to VMs)
- **Application Insights SDK** - Application-level instrumentation (integrated in app code)
- **Azure Diagnostics Extension** - Legacy VM diagnostics

This template includes Application Insights for comprehensive application monitoring, which provides:
- Request/response tracking
- Dependency tracking
- Exception logging
- Custom telemetry
- Live metrics
- Availability tests

## 🏗️ Architecture

```
Azure Subscription
└── Resource Group
    ├── Log Analytics Workspace
    │   └── Data collection & retention
    │
    ├── Application Insights
    │   ├── Connected to Log Analytics
    │   └── Application telemetry
    │
    ├── App Service Plan
    │   └── Compute resources
    │
    └── App Service (Web App)
        ├── System-assigned managed identity
        ├── HTTPS only
        ├── TLS 1.2 minimum
        └── Application Insights integration
```

## 📁 Repository Structure

```
.
├── .github/
│   └── workflows/
│       └── deploy-infra.yml        # GitHub Actions CI/CD workflow
├── infra/                          # Infrastructure code directory
│   ├── main.bicep                  # Main orchestration template
│   ├── main.bicepparam             # Bicep parameters file
│   ├── modules/
│   │   └── core-infrastructure.bicep  # Core infrastructure module
│   └── .azure/
│       ├── dev.parameters.json     # Development environment parameters
│       └── prod.parameters.json    # Production environment parameters
├── scripts/                        # Deployment scripts
│   ├── deploy.ps1                  # PowerShell deployment script
│   └── deploy.sh                   # Bash deployment script
└── README.md                       # This file
```

## 🚀 Prerequisites

- **Azure CLI** - [Install Azure CLI](https://docs.microsoft.com/cli/azure/install-azure-cli)
- **Bicep CLI** - Installed automatically via Azure CLI
- **Azure Subscription** - With appropriate permissions
- **PowerShell 7+** (for Windows deployment script) or **Bash** (for Linux/macOS)

### Verify Prerequisites

```powershell
# Check Azure CLI
az version

# Check Bicep
az bicep version

# Login to Azure
az login

# Set subscription (optional)
az account set --subscription "your-subscription-id"
```

## 🔧 Configuration

### Resource Naming Convention

This template follows Azure naming best practices:

| Resource Type | Prefix | Example |
|--------------|--------|---------|
| Resource Group | `rg-` | `rg-infra-demo-dev` |
| App Service Plan | `asp-` | `asp-infra-demo-dev` |
| App Service | `app-` | `app-infra-demo-dev` |
| Application Insights | `appi-` | `appi-infra-demo-dev` |
| Log Analytics Workspace | `log-` | `log-infra-demo-dev` |

### Parameters

Key parameters you can configure:

| Parameter | Description | Default | Allowed Values |
|-----------|-------------|---------|----------------|
| `environment` | Environment name | `dev` | `dev`, `staging`, `prod` |
| `location` | Azure region | `eastus` | Any Azure region |
| `appServicePlanSku` | App Service Plan tier | `B1` | `F1`, `B1-B3`, `S1-S3`, `P1v2-P3v3` |
| `logAnalyticsRetentionDays` | Log retention period | `30` | `30-730` |

### Environment-Specific Parameters

Edit the parameter files in `infra/.azure/` directory:

- **Development**: `infra/.azure/dev.parameters.json`
- **Production**: `infra/.azure/prod.parameters.json`

## 📦 Deployment

### Option 1: PowerShell (Windows)

```powershell
# Deploy to development environment
.\scripts\deploy.ps1 -Environment dev

# Deploy to production environment
.\scripts\deploy.ps1 -Environment prod

# Deploy to specific subscription
.\scripts\deploy.ps1 -Environment dev -SubscriptionId "your-subscription-id"

# Validate deployment without executing
.\scripts\deploy.ps1 -Environment dev -ValidateOnly

# Preview changes (What-If)
.\scripts\deploy.ps1 -Environment dev -WhatIf
```

### Option 2: Bash (Linux/macOS)

```bash
# Make script executable
chmod +x scripts/deploy.sh

# Deploy to development environment
./scripts/deploy.sh dev

# Deploy to production environment
./scripts/deploy.sh prod

# Deploy to specific subscription
./scripts/deploy.sh dev "your-subscription-id"

# Validate deployment without executing
VALIDATE_ONLY=true ./scripts/deploy.sh dev

# Preview changes (What-If)
WHAT_IF=true ./scripts/deploy.sh dev
```

### Option 3: Azure CLI (Manual)

```bash
# Ensure resource group exists
az group create --name rg-infra-demo-dev --location centralus

# Development deployment
az deployment group create \
  --name "infra-deployment-dev" \
  --resource-group rg-infra-demo-dev \
  --template-file infra/main.bicep \
  --parameters infra/.azure/dev.parameters.json

# Production deployment
az deployment group create \
  --name "infra-deployment-prod" \
  --resource-group rg-infra-demo-prod \
  --template-file infra/main.bicep \
  --parameters infra/.azure/prod.parameters.json
```

### Option 4: Using Bicep Parameters File

```bash
az deployment group create \
  --name "infra-deployment" \
  --resource-group rg-infra-demo-dev \
  --parameters infra/main.bicepparam
```

## 🔍 Validation & Testing

### Validate Template Syntax

```bash
# Build and validate Bicep template
az bicep build --file infra/main.bicep

# Validate deployment
az deployment group validate \
  --resource-group rg-infra-demo-dev \
  --template-file infra/main.bicep \
  --parameters infra/.azure/dev.parameters.json
```

### What-If Analysis

Preview changes before deployment:

```bash
az deployment group what-if \
  --resource-group rg-infra-demo-dev \
  --template-file infra/main.bicep \
  --parameters infra/.azure/dev.parameters.json
```

## 📊 Outputs

After successful deployment, the following outputs are available:

| Output | Description |
|--------|-------------|
| `appServicePlanId` | Resource ID of the App Service Plan |
| `appServiceDefaultHostname` | Default hostname of the App Service |
| `appServiceUrl` | HTTPS URL of the App Service |
| `appInsightsInstrumentationKey` | Application Insights instrumentation key (secure) |
| `appInsightsConnectionString` | Application Insights connection string (secure) |
| `logAnalyticsWorkspaceId` | Resource ID of Log Analytics Workspace |

### View Deployment Outputs

```bash
# View outputs
az deployment group show \
  --resource-group rg-infra-demo-dev \
  --name "infra-deployment-dev" \
  --query 'properties.outputs'
```

## 🔒 Security Features

This template implements security best practices:

- ✅ **HTTPS Only** - All HTTP traffic redirected to HTTPS
- ✅ **TLS 1.2 Minimum** - Modern encryption standards
- ✅ **FTPS Only** - Secure file transfer
- ✅ **Managed Identity** - System-assigned identity for secure authentication
- ✅ **IP Masking Disabled** - Optional, can be enabled for privacy
- ✅ **Local Auth Control** - Can be disabled for AAD-only access
- ✅ **Health Check Endpoint** - `/health` endpoint monitoring

## 🏷️ Resource Tagging

All resources are tagged with:

```json
{
  "Environment": "dev|staging|prod",
  "ManagedBy": "Bicep",
  "Project": "InfraDemo",
  "CostCenter": "Engineering",
  "Owner": "DevOps Team"
}
```

Customize tags in the parameter files.

## 🧹 Cleanup

To delete all deployed resources:

```bash
# Delete resource group and all resources
az group delete --name rg-infra-demo-dev --yes --no-wait
```

## 📚 Additional Resources

- [Azure Bicep Documentation](https://learn.microsoft.com/azure/azure-resource-manager/bicep/)
- [Azure App Service Documentation](https://learn.microsoft.com/azure/app-service/)
- [Application Insights Documentation](https://learn.microsoft.com/azure/azure-monitor/app/app-insights-overview)
- [Log Analytics Workspace Documentation](https://learn.microsoft.com/azure/azure-monitor/logs/log-analytics-overview)
- [Azure Naming Conventions](https://learn.microsoft.com/azure/cloud-adoption-framework/ready/azure-best-practices/resource-naming)

## 🐛 Troubleshooting

### Common Issues

**Issue**: Bicep not found
```bash
# Install Bicep
az bicep install

# Upgrade Bicep
az bicep upgrade
```

**Issue**: App Service name already exists
- App Service names must be globally unique
- Update `appServiceName` parameter with a unique value

**Issue**: Deployment validation fails
```bash
# Check detailed error
az deployment group validate \
  --resource-group rg-infra-demo-dev \
  --template-file infra/main.bicep \
  --parameters infra/.azure/dev.parameters.json \
  --output json
```

**Issue**: Free tier limitations
- Free tier (F1) doesn't support Always On
- Consider upgrading to Basic (B1) or higher

## 🤝 Contributing

1. Create a feature branch
2. Make your changes
3. Test deployment in development environment
4. Submit a pull request

## 📄 License

This project is licensed under the MIT License.

## ✨ Features

- ✅ Modular Bicep templates
- ✅ Environment-specific parameter files
- ✅ Automated deployment scripts (PowerShell & Bash)
- ✅ Comprehensive validation
- ✅ What-If analysis support
- ✅ Security best practices
- ✅ Application monitoring with Application Insights
- ✅ Centralized logging with Log Analytics
- ✅ Resource tagging strategy
- ✅ CI/CD with GitHub Actions
- ✅ Detailed documentation

## 🎯 Next Steps

1. **Deploy the infrastructure** using one of the deployment methods above
2. **Deploy your application** to the App Service
3. **Configure Application Insights** in your application code
4. **Set up custom domains** and SSL certificates if needed
5. **Configure scaling rules** based on your application needs

---

**Last Updated**: March 5, 2026  
**Bicep Version**: Latest  
**Azure CLI Version**: Latest