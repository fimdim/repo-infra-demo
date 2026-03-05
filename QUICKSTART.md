# Quick Start Guide

Get your Azure infrastructure up and running in 5 minutes!

## 🎯 Prerequisites Check

```powershell
# Check Azure CLI is installed
az version

# Login to Azure
az login

# Verify your subscription
az account show
```

## 🚀 Deploy in 3 Steps

### Step 1: Clone or Navigate to Repository

```powershell
cd c:\Users\fimdimag\Downloads\infra-community\repo-infra-demo
```

### Step 2: Customize Parameters (Optional)

Edit `infra/main.bicepparam` to customize resource names:

```bicep
param appServicePlanName = 'asp-YOUR-PROJECT-dev'
param appServiceName = 'app-YOUR-UNIQUE-NAME-dev'
```

> **Note**: App Service names must be globally unique across all of Azure!

### Step 3: Deploy

#### Option A: PowerShell (Recommended for Windows)

```powershell
.\scripts\deploy.ps1 -Environment dev
```

#### Option B: Azure CLI

```bash
# Ensure resource group exists
az group create --name rg-infra-demo-dev --location centralus

# Deploy
az deployment group create \
  --name "infra-deployment-dev" \
  --resource-group rg-infra-demo-dev \
  --template-file infra/main.bicep \
  --parameters infra/main.bicepparam
```

## ⏱️ Deployment Timeline

- **Validation**: ~30 seconds
- **Log Analytics Workspace**: ~1-2 minutes
- **Application Insights**: ~30 seconds
- **App Service Plan**: ~30 seconds
- **App Service**: ~1-2 minutes

**Total Time**: ~4-6 minutes

## ✅ Verify Deployment

### Check Deployment Status

```powershell
# List all resources in the resource group
az resource list --resource-group rg-infra-demo-dev --output table
```

### Get Deployment Outputs

```powershell
# View all outputs
az deployment group show \
  --resource-group rg-infra-demo-dev \
  --name "infra-deployment-dev" \
  --query 'properties.outputs'
```

### Access Your Web App

```powershell
# Get the URL
az webapp show \
  --name app-infra-demo-dev \
  --resource-group rg-infra-demo-dev \
  --query 'defaultHostName' \
  --output tsv
```

Open the URL in your browser: `https://app-infra-demo-dev.azurewebsites.net`

## 🔧 What Gets Deployed?

```
✓ Resource Group (rg-infra-demo-dev) ← pre-created
  ✓ Log Analytics Workspace (log-infra-demo-dev)
  ✓ Application Insights (appi-infra-demo-dev)
  ✓ App Service Plan (asp-infra-demo-dev) - Basic F1
  ✓ Web App (app-infra-demo-dev)
    ✓ HTTPS enforced
    ✓ System-assigned managed identity
    ✓ Application Insights auto-instrumentation
```

## 📊 View Monitoring Data

### Application Insights

```powershell
# Open Application Insights in Azure Portal
az monitor app-insights component show \
  --app appi-infra-demo-dev \
  --resource-group rg-infra-demo-dev \
  --query 'id' \
  --output tsv
```

Navigate to: Azure Portal > Application Insights > appi-infra-demo-dev

### Log Analytics

Navigate to: Azure Portal > Log Analytics Workspaces > log-infra-demo-dev

Example query:
```kql
AppRequests
| where TimeGenerated > ago(1h)
| summarize count() by bin(TimeGenerated, 5m)
| render timechart
```

## 🎨 Deploy to Production

When ready for production:

```powershell
# Update production parameters
# Edit infra/.azure/prod.parameters.json

# Deploy to production
.\scripts\deploy.ps1 -Environment prod
```

Production uses:
- Premium P1v3 App Service Plan
- 90 days log retention
- Production-optimized settings

## 🧹 Clean Up

Remove all resources:

```powershell
# Delete the resource group (deletes all resources)
az group delete --name rg-infra-demo-dev --yes --no-wait
```

## 🆘 Troubleshooting

### Issue: App Service name already exists

**Error**: "The requested site name is not available"

**Solution**: Update `appServiceName` in `infra/main.bicepparam` with a unique value:

```bicep
param appServiceName = 'app-YOUR-UNIQUE-NAME-12345-dev'
```

### Issue: Bicep not found

```powershell
# Install Bicep
az bicep install

# Verify installation
az bicep version
```

### Issue: Insufficient permissions

Ensure you have:
- Contributor role on the subscription
- Or Owner role for full access

```powershell
# Check your role assignments
az role assignment list --assignee $(az account show --query user.name -o tsv) --output table
```

## 📖 Next Steps

1. **Deploy Sample Application**
   - Clone a starter template
   - Configure CI/CD with GitHub Actions
   - Deploy to your new App Service

2. **Configure Custom Domain**
   ```powershell
   az webapp config hostname add \
     --webapp-name app-infra-demo-dev \
     --resource-group rg-infra-demo-dev \
     --hostname www.yourdomain.com
   ```

3. **Enable Auto-scaling**
   - Navigate to App Service Plan in Azure Portal
   - Configure scale-out rules based on CPU/Memory

4. **Set Up Alerts**
   - Application Insights > Alerts
   - Create alerts for response time, errors, availability

5. **Review Security**
   - Enable Azure AD authentication
   - Configure IP restrictions if needed
   - Review managed identity permissions

## 📚 Learn More

- [Full Documentation](README.md)
- [Architecture Details](ARCHITECTURE.md)
- [Azure App Service Best Practices](https://learn.microsoft.com/azure/app-service/app-service-best-practices)

---

**Quick Links:**
- [Azure Portal](https://portal.azure.com)
- [Application Insights](https://portal.azure.com/#blade/HubsExtension/BrowseResource/resourceType/microsoft.insights%2Fcomponents)
- [App Services](https://portal.azure.com/#blade/HubsExtension/BrowseResource/resourceType/Microsoft.Web%2Fsites)

**Need Help?** Check the [Troubleshooting Section](README.md#-troubleshooting) in the main README.
