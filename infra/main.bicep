// ==========================================
// Azure Infrastructure - Bicep Template
// ==========================================
// This template deploys:
// - App Service Plan
// - App Service (Web App)
// - Application Insights
// - Log Analytics Workspace
//
// Note: "Azure SRE Agent" is not a standard Azure resource.
// If you need monitoring agents, consider:
// - Azure Monitor Agent (deployed separately)
// - Application Insights SDK (application-level)
// - Azure Diagnostics Extension (VM-level)
// ==========================================

// ==========================================
// Parameters
// ==========================================

@description('The Azure region for all resources')
param location string = 'eastus'

@description('The name of the App Service Plan')
param appServicePlanName string

@description('The name of the App Service (Web App)')
param appServiceName string

@description('The name of the Application Insights instance')
param appInsightsName string

@description('The name of the Log Analytics Workspace')
param logAnalyticsWorkspaceName string

@description('Environment name (e.g., dev, staging, prod)')
@allowed([
  'dev'
  'staging'
  'prod'
])
param environment string = 'dev'

@description('App Service Plan SKU')
@allowed([
  'F1'  // Free
  'B1'  // Basic
  'B2'
  'B3'
  'S1'  // Standard
  'S2'
  'S3'
  'P1v2'  // Premium V2
  'P2v2'
  'P3v2'
  'P1v3'  // Premium V3
  'P2v3'
  'P3v3'
])
param appServicePlanSku string = 'F1'

@description('Log Analytics Workspace retention in days')
@minValue(30)
@maxValue(730)
param logAnalyticsRetentionDays int = 30

@description('Tags to apply to all resources')
param tags object = {
  Environment: environment
  ManagedBy: 'Bicep'
  Project: 'InfraDemo'
}

@description('Enable CPU-based autoscale for the App Service Plan (requires Standard tier or higher)')
param enableAutoscale bool = false

@description('Minimum number of App Service Plan instances when autoscale is enabled')
@minValue(1)
@maxValue(10)
param autoscaleMinCount int = 1

@description('Maximum number of App Service Plan instances when autoscale is enabled')
@minValue(1)
@maxValue(10)
param autoscaleMaxCount int = 3

@description('Default number of App Service Plan instances when autoscale is enabled')
@minValue(1)
@maxValue(10)
param autoscaleDefaultCount int = 1

@description('CPU percentage threshold to trigger scale-out')
@minValue(1)
@maxValue(99)
param autoscaleCpuScaleOutThreshold int = 70

@description('CPU percentage threshold to trigger scale-in')
@minValue(1)
@maxValue(99)
param autoscaleCpuScaleInThreshold int = 30

@description('Email address to receive infrastructure alerts. Must be a real monitored address — replace the default before deploying to any environment.')
param alertsEmail string = 'ops@example.com'

// ==========================================
// Module: Core Infrastructure
// ==========================================

module coreInfra 'modules/core-infrastructure.bicep' = {
  name: 'core-infrastructure-deployment'
  params: {
    location: location
    appServicePlanName: appServicePlanName
    appServiceName: appServiceName
    appInsightsName: appInsightsName
    logAnalyticsWorkspaceName: logAnalyticsWorkspaceName
    appServicePlanSku: appServicePlanSku
    logAnalyticsRetentionDays: logAnalyticsRetentionDays
    tags: tags
    enableAutoscale: enableAutoscale
    autoscaleMinCount: autoscaleMinCount
    autoscaleMaxCount: autoscaleMaxCount
    autoscaleDefaultCount: autoscaleDefaultCount
    autoscaleCpuScaleOutThreshold: autoscaleCpuScaleOutThreshold
    autoscaleCpuScaleInThreshold: autoscaleCpuScaleInThreshold
    alertsEmail: alertsEmail
    environment: environment
  }
}

// ==========================================
// Outputs
// ==========================================

@description('The App Service Plan ID')
output appServicePlanId string = coreInfra.outputs.appServicePlanId

@description('The App Service default hostname')
output appServiceDefaultHostname string = coreInfra.outputs.appServiceDefaultHostname

@description('The App Service URL')
output appServiceUrl string = coreInfra.outputs.appServiceUrl

@description('Application Insights Instrumentation Key')
@secure()
output appInsightsInstrumentationKey string = coreInfra.outputs.appInsightsInstrumentationKey

@description('Application Insights Connection String')
@secure()
output appInsightsConnectionString string = coreInfra.outputs.appInsightsConnectionString

@description('Log Analytics Workspace ID')
output logAnalyticsWorkspaceId string = coreInfra.outputs.logAnalyticsWorkspaceId

@description('Autoscale settings resource ID')
output autoscaleSettingsId string = coreInfra.outputs.autoscaleSettingsId

@description('HTTP 5xx alert rule resource ID')
output http5xxAlertId string = coreInfra.outputs.http5xxAlertId

@description('Alert action group resource ID')
output alertActionGroupId string = coreInfra.outputs.alertActionGroupId
