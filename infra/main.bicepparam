// ==========================================
// Parameters File for Azure Infrastructure
// ==========================================
// This file contains the parameter values for deploying
// the infrastructure to your Azure subscription
// ==========================================

using './main.bicep'

// ==========================================
// Resource Naming
// ==========================================

param appServicePlanName = 'asp-infra-demo-dev'
param appServiceName = 'app-infra-demo-dev'
param appInsightsName = 'appi-infra-demo-dev'
param logAnalyticsWorkspaceName = 'log-infra-demo-dev'

// ==========================================
// Configuration
// ==========================================

param location = 'centralus'
param environment = 'dev'
param appServicePlanSku = 'F1'
param logAnalyticsRetentionDays = 30

// ==========================================
// Tags
// ==========================================

param tags = {
  Environment: 'dev'
  ManagedBy: 'Bicep'
  Project: 'InfraDemo'
  CostCenter: 'Engineering'
  Owner: 'DevOps Team'
}

// ==========================================
// Autoscale & Alerting
// ==========================================

param enableAutoscale = false
param autoscaleMinCount = 1
param autoscaleMaxCount = 3
param autoscaleDefaultCount = 1
param autoscaleCpuScaleOutThreshold = 70
param autoscaleCpuScaleInThreshold = 30
param alertsEmail = 'ops@example.com'  // TODO: replace with a real monitored address before deploying to any environment
