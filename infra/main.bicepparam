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
// Autoscale & Alerting
// ==========================================

param autoscaleMinCount = 1
param autoscaleMaxCount = 3
param autoscaleDefaultCount = 1
param cpuScaleOutThreshold = 70
param cpuScaleInThreshold = 25
param cpuAlertThreshold = 80
param memoryAlertThreshold = 85
param http5xxAlertThreshold = 1
param alertEmailAddress = ''
param actionGroupName = 'ag-infra-demo-dev'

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
