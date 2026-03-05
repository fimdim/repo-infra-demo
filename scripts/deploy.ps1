# ==========================================
# Azure Infrastructure Deployment Script
# ==========================================
# This script deploys the Bicep infrastructure to Azure
# Prerequisites:
# - Azure CLI installed and authenticated
# - Appropriate permissions in the target subscription
# ==========================================

param(
    [Parameter(Mandatory = $false)]
    [ValidateSet('dev', 'staging', 'prod')]
    [string]$Environment = 'dev',
    
    [Parameter(Mandatory = $false)]
    [string]$SubscriptionId,
    
    [Parameter(Mandatory = $false)]
    [switch]$WhatIf,
    
    [Parameter(Mandatory = $false)]
    [switch]$ValidateOnly
)

# Script configuration
$ErrorActionPreference = 'Stop'
$bicepFile = Join-Path $PSScriptRoot '..\infra\main.bicep'
$parametersFile = Join-Path $PSScriptRoot '..\infra\main.bicepparam'
$resourceGroupName = "rg-infra-demo-$Environment"
$deploymentName = "infra-deployment-$Environment-$(Get-Date -Format 'yyyyMMdd-HHmmss')"

# ==========================================
# Functions
# ==========================================

function Write-ColorOutput {
    param(
        [string]$Message,
        [string]$Color = 'White'
    )
    Write-Host $Message -ForegroundColor $Color
}

function Test-Prerequisites {
    Write-ColorOutput "`n=== Checking Prerequisites ===" -Color Cyan
    
    # Check if Azure CLI is installed
    try {
        $azVersion = az version --output json | ConvertFrom-Json
        Write-ColorOutput "✓ Azure CLI version: $($azVersion.'azure-cli')" -Color Green
    }
    catch {
        Write-ColorOutput "✗ Azure CLI is not installed or not in PATH" -Color Red
        throw "Please install Azure CLI: https://docs.microsoft.com/cli/azure/install-azure-cli"
    }
    
    # Check if Bicep is available
    try {
        $bicepVersion = az bicep version
        Write-ColorOutput "✓ Bicep version: $bicepVersion" -Color Green
    }
    catch {
        Write-ColorOutput "! Bicep not found. Installing Bicep CLI..." -Color Yellow
        az bicep install
        Write-ColorOutput "✓ Bicep installed successfully" -Color Green
    }
    
    # Check if user is logged in
    try {
        $account = az account show --output json | ConvertFrom-Json
        Write-ColorOutput "✓ Logged in as: $($account.user.name)" -Color Green
    }
    catch {
        Write-ColorOutput "✗ Not logged in to Azure" -Color Red
        throw "Please run 'az login' to authenticate"
    }
}

function Set-TargetSubscription {
    if ($SubscriptionId) {
        Write-ColorOutput "`n=== Setting Target Subscription ===" -Color Cyan
        az account set --subscription $SubscriptionId
        $subscription = az account show --output json | ConvertFrom-Json
        Write-ColorOutput "✓ Using subscription: $($subscription.name) ($($subscription.id))" -Color Green
    }
    else {
        $subscription = az account show --output json | ConvertFrom-Json
        Write-ColorOutput "`nℹ Using current subscription: $($subscription.name) ($($subscription.id))" -Color Yellow
    }
}

function Test-BicepFile {
    Write-ColorOutput "`n=== Validating Bicep Template ===" -Color Cyan
    
    if (-not (Test-Path $bicepFile)) {
        throw "Bicep file not found: $bicepFile"
    }
    
    Write-ColorOutput "✓ Bicep file found: $bicepFile" -Color Green
    
    # Build Bicep to validate syntax
    Write-ColorOutput "Building Bicep template..." -Color White
    az bicep build --file $bicepFile
    Write-ColorOutput "✓ Bicep template is valid" -Color Green
}

function Test-ParametersFile {
    Write-ColorOutput "`n=== Validating Parameters File ===" -Color Cyan
    
    if (-not (Test-Path $parametersFile)) {
        throw "Parameters file not found: $parametersFile"
    }
    
    Write-ColorOutput "✓ Parameters file found: $parametersFile" -Color Green
}

function New-ResourceGroup {
    Write-ColorOutput "`n=== Ensuring Resource Group Exists ===" -Color Cyan
    
    # Read location from bicepparam file
    $paramContent = Get-Content $parametersFile -Raw
    if ($paramContent -match "param\s+location\s*=\s*'([^']+)'") {
        $script:deploymentLocation = $Matches[1]
    } else {
        $script:deploymentLocation = 'centralus'
    }
    
    $rgExists = az group exists --name $resourceGroupName --output tsv
    if ($rgExists -eq 'true') {
        Write-ColorOutput "✓ Resource group '$resourceGroupName' already exists" -Color Green
    } else {
        Write-ColorOutput "Creating resource group '$resourceGroupName' in '$script:deploymentLocation'..." -Color White
        az group create --name $resourceGroupName --location $script:deploymentLocation --output none
        Write-ColorOutput "✓ Resource group '$resourceGroupName' created" -Color Green
    }
}

function Invoke-Deployment {
    Write-ColorOutput "`n=== Deploying Infrastructure ===" -Color Cyan
    Write-ColorOutput "Environment: $Environment" -Color White
    Write-ColorOutput "Resource Group: $resourceGroupName" -Color White
    Write-ColorOutput "Deployment Name: $deploymentName" -Color White
    
    $deploymentArgs = @(
        'deployment', 'group', 'create',
        '--name', $deploymentName,
        '--resource-group', $resourceGroupName,
        '--template-file', $bicepFile,
        '--parameters', $parametersFile
    )
    
    if ($WhatIf) {
        Write-ColorOutput "`n=== Running What-If Analysis ===" -Color Yellow
        $deploymentArgs += '--what-if'
    }
    
    if ($ValidateOnly) {
        Write-ColorOutput "`n=== Running Validation Only ===" -Color Yellow
        & az deployment group validate `
            --resource-group $resourceGroupName `
            --template-file $bicepFile `
            --parameters $parametersFile
        
        if ($LASTEXITCODE -eq 0) {
            Write-ColorOutput "`n✓ Validation successful!" -Color Green
        }
        else {
            Write-ColorOutput "`n✗ Validation failed!" -Color Red
            exit 1
        }
        return
    }
    
    Write-ColorOutput "`nStarting deployment..." -Color White
    & az @deploymentArgs
    
    if ($LASTEXITCODE -eq 0) {
        Write-ColorOutput "`n✓ Deployment completed successfully!" -Color Green
        
        # Get deployment outputs with retry logic
        Write-ColorOutput "`n=== Deployment Outputs ===" -Color Cyan
        $maxRetries = 3
        $retryCount = 0
        $outputsRetrieved = $false
        
        while (-not $outputsRetrieved -and $retryCount -lt $maxRetries) {
            try {
                Start-Sleep -Seconds 2  # Brief pause to ensure deployment is fully processed
                $outputsJson = az deployment group show `
                    --resource-group $resourceGroupName `
                    --name $deploymentName `
                    --query 'properties.outputs' `
                    --output json 2>$null
                
                if ($outputsJson -and $LASTEXITCODE -eq 0) {
                    $outputs = $outputsJson | ConvertFrom-Json
                    
                    if ($outputs -and $outputs.PSObject.Properties) {
                        $outputs.PSObject.Properties | ForEach-Object {
                            Write-ColorOutput "$($_.Name): $($_.Value.value)" -Color White
                        }
                        $outputsRetrieved = $true
                    }
                }
            }
            catch {
                $retryCount++
                if ($retryCount -lt $maxRetries) {
                    Write-ColorOutput "! Retrying to fetch outputs... ($retryCount/$maxRetries)" -Color Yellow
                    Start-Sleep -Seconds 2
                }
            }
        }
        
        if (-not $outputsRetrieved) {
            Write-ColorOutput "! Unable to retrieve deployment outputs. You can view them later using:" -Color Yellow
            Write-ColorOutput "  az deployment group show --resource-group $resourceGroupName --name $deploymentName --query 'properties.outputs'" -Color White
        }
    }
    else {
        Write-ColorOutput "`n✗ Deployment failed!" -Color Red
        exit 1
    }
}

# ==========================================
# Main Execution
# ==========================================

try {
    Write-ColorOutput "`n╔════════════════════════════════════════════════╗" -Color Cyan
    Write-ColorOutput "║   Azure Infrastructure Deployment Script      ║" -Color Cyan
    Write-ColorOutput "╚════════════════════════════════════════════════╝" -Color Cyan
    
    Test-Prerequisites
    Set-TargetSubscription
    Test-BicepFile
    Test-ParametersFile
    New-ResourceGroup
    Invoke-Deployment
    
    Write-ColorOutput "`n╔════════════════════════════════════════════════╗" -Color Green
    Write-ColorOutput "║   Deployment Process Completed Successfully   ║" -Color Green
    Write-ColorOutput "╚════════════════════════════════════════════════╝" -Color Green
}
catch {
    Write-ColorOutput "`n╔════════════════════════════════════════════════╗" -Color Red
    Write-ColorOutput "║   Deployment Failed                            ║" -Color Red
    Write-ColorOutput "╚════════════════════════════════════════════════╝" -Color Red
    Write-ColorOutput "`nError: $_" -Color Red
    exit 1
}
