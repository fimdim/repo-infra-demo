#!/bin/bash
# ==========================================
# Azure Infrastructure Deployment Script (Bash)
# ==========================================
# This script deploys the Bicep infrastructure to Azure
# Prerequisites:
# - Azure CLI installed and authenticated
# - Appropriate permissions in the target subscription
# ==========================================

set -e

# Default values
ENVIRONMENT="${1:-dev}"
SUBSCRIPTION_ID="${2:-}"
WHAT_IF="${WHAT_IF:-false}"
VALIDATE_ONLY="${VALIDATE_ONLY:-false}"

# Script configuration
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BICEP_FILE="$SCRIPT_DIR/../infra/main.bicep"
PARAMETERS_FILE="$SCRIPT_DIR/../infra/.azure/${ENVIRONMENT}.parameters.json"
DEPLOYMENT_NAME="infra-deployment-${ENVIRONMENT}-$(date +%Y%m%d-%H%M%S)"

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

# ==========================================
# Functions
# ==========================================

print_color() {
    local color=$1
    shift
    echo -e "${color}$@${NC}"
}

print_header() {
    print_color "$CYAN" "\n=== $1 ==="
}

check_prerequisites() {
    print_header "Checking Prerequisites"
    
    # Check if Azure CLI is installed
    if ! command -v az &> /dev/null; then
        print_color "$RED" "✗ Azure CLI is not installed"
        echo "Please install Azure CLI: https://docs.microsoft.com/cli/azure/install-azure-cli"
        exit 1
    fi
    
    AZ_VERSION=$(az version --query '"azure-cli"' -o tsv)
    print_color "$GREEN" "✓ Azure CLI version: $AZ_VERSION"
    
    # Check if Bicep is available
    if ! az bicep version &> /dev/null; then
        print_color "$YELLOW" "! Bicep not found. Installing Bicep CLI..."
        az bicep install
        print_color "$GREEN" "✓ Bicep installed successfully"
    else
        BICEP_VERSION=$(az bicep version)
        print_color "$GREEN" "✓ $BICEP_VERSION"
    fi
    
    # Check if user is logged in
    if ! az account show &> /dev/null; then
        print_color "$RED" "✗ Not logged in to Azure"
        echo "Please run 'az login' to authenticate"
        exit 1
    fi
    
    USER_NAME=$(az account show --query 'user.name' -o tsv)
    print_color "$GREEN" "✓ Logged in as: $USER_NAME"
}

set_target_subscription() {
    if [ -n "$SUBSCRIPTION_ID" ]; then
        print_header "Setting Target Subscription"
        az account set --subscription "$SUBSCRIPTION_ID"
        
        SUBSCRIPTION_NAME=$(az account show --query 'name' -o tsv)
        SUBSCRIPTION_ID_CURRENT=$(az account show --query 'id' -o tsv)
        print_color "$GREEN" "✓ Using subscription: $SUBSCRIPTION_NAME ($SUBSCRIPTION_ID_CURRENT)"
    else
        SUBSCRIPTION_NAME=$(az account show --query 'name' -o tsv)
        SUBSCRIPTION_ID_CURRENT=$(az account show --query 'id' -o tsv)
        print_color "$YELLOW" "\nℹ Using current subscription: $SUBSCRIPTION_NAME ($SUBSCRIPTION_ID_CURRENT)"
    fi
}

validate_bicep_file() {
    print_header "Validating Bicep Template"
    
    if [ ! -f "$BICEP_FILE" ]; then
        print_color "$RED" "✗ Bicep file not found: $BICEP_FILE"
        exit 1
    fi
    
    print_color "$GREEN" "✓ Bicep file found: $BICEP_FILE"
    
    # Build Bicep to validate syntax
    echo "Building Bicep template..."
    az bicep build --file "$BICEP_FILE"
    print_color "$GREEN" "✓ Bicep template is valid"
}

validate_parameters_file() {
    print_header "Validating Parameters File"
    
    if [ ! -f "$PARAMETERS_FILE" ]; then
        print_color "$RED" "✗ Parameters file not found: $PARAMETERS_FILE"
        exit 1
    fi
    
    print_color "$GREEN" "✓ Parameters file found: $PARAMETERS_FILE"
    
    # Validate parameters file JSON
    if ! jq empty "$PARAMETERS_FILE" 2>/dev/null; then
        print_color "$RED" "✗ Invalid JSON in parameters file"
        exit 1
    fi
    
    print_color "$GREEN" "✓ Parameters file is valid JSON"
}

deploy_infrastructure() {
    print_header "Deploying Infrastructure"
    echo "Environment: $ENVIRONMENT"
    echo "Deployment Name: $DEPLOYMENT_NAME"
    
    if [ "$VALIDATE_ONLY" = "true" ]; then
        print_header "Running Validation Only"
        az deployment sub validate \
            --location eastus \
            --template-file "$BICEP_FILE" \
            --parameters "$PARAMETERS_FILE"
        
        print_color "$GREEN" "\n✓ Validation successful!"
        return
    fi
    
    DEPLOYMENT_ARGS=(
        "deployment" "sub" "create"
        "--name" "$DEPLOYMENT_NAME"
        "--location" "eastus"
        "--template-file" "$BICEP_FILE"
        "--parameters" "$PARAMETERS_FILE"
    )
    
    if [ "$WHAT_IF" = "true" ]; then
        print_header "Running What-If Analysis"
        DEPLOYMENT_ARGS+=("--what-if")
    fi
    
    echo -e "\nStarting deployment..."
    az "${DEPLOYMENT_ARGS[@]}"
    
    if [ $? -eq 0 ]; then
        print_color "$GREEN" "\n✓ Deployment completed successfully!"
        
        # Get deployment outputs
        print_header "Deployment Outputs"
        az deployment sub show \
            --name "$DEPLOYMENT_NAME" \
            --query 'properties.outputs' \
            --output json | jq -r 'to_entries[] | "\(.key): \(.value.value)"'
    else
        print_color "$RED" "\n✗ Deployment failed!"
        exit 1
    fi
}

# ==========================================
# Main Execution
# ==========================================

print_color "$CYAN" "\n╔════════════════════════════════════════════════╗"
print_color "$CYAN" "║   Azure Infrastructure Deployment Script      ║"
print_color "$CYAN" "╚════════════════════════════════════════════════╝"

check_prerequisites
set_target_subscription
validate_bicep_file
validate_parameters_file
deploy_infrastructure

print_color "$GREEN" "\n╔════════════════════════════════════════════════╗"
print_color "$GREEN" "║   Deployment Process Completed Successfully   ║"
print_color "$GREEN" "╚════════════════════════════════════════════════╝"
