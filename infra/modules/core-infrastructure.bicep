// ==========================================
// Core Infrastructure Module
// ==========================================
// Deploys:
// - Log Analytics Workspace
// - Application Insights
// - App Service Plan
// - App Service (Web App)
// ==========================================

@description('The Azure region for all resources')
param location string

@description('The name of the App Service Plan')
param appServicePlanName string

@description('The name of the App Service (Web App)')
param appServiceName string

@description('The name of the Application Insights instance')
param appInsightsName string

@description('The name of the Log Analytics Workspace')
param logAnalyticsWorkspaceName string

@description('App Service Plan SKU')
param appServicePlanSku string

@description('Log Analytics Workspace retention in days')
param logAnalyticsRetentionDays int

@description('Tags to apply to all resources')
param tags object

@description('Minimum number of App Service instances for autoscale')
@minValue(1)
@maxValue(10)
param autoscaleMinCount int = 1

@description('Maximum number of App Service instances for autoscale')
@minValue(1)
@maxValue(10)
param autoscaleMaxCount int = 3

@description('Default number of App Service instances for autoscale')
@minValue(1)
@maxValue(10)
param autoscaleDefaultCount int = 1

@description('CPU percentage threshold to trigger scale-out')
@minValue(50)
@maxValue(95)
param cpuScaleOutThreshold int = 70

@description('CPU percentage threshold to trigger scale-in')
@minValue(5)
@maxValue(50)
param cpuScaleInThreshold int = 25

@description('CPU percentage threshold for the high-CPU metric alert')
@minValue(50)
@maxValue(100)
param cpuAlertThreshold int = 80

@description('Memory percentage threshold for the high-memory metric alert')
@minValue(50)
@maxValue(100)
param memoryAlertThreshold int = 85

@description('Count of HTTP 5xx errors threshold for the error-rate metric alert')
@minValue(0)
@maxValue(100)
param http5xxAlertThreshold int = 1

@description('Email address to receive metric alert notifications')
param alertEmailAddress string = ''

@description('Name of the alert action group (e.g., ag-infra-demo-dev)')
param actionGroupName string

// ==========================================
// Variables
// ==========================================

// Clamp autoscaleDefaultCount within [autoscaleMinCount, autoscaleMaxCount]
var autoscaleDefaultClamped = max(autoscaleMinCount, min(autoscaleMaxCount, autoscaleDefaultCount))

// ==========================================
// Log Analytics Workspace
// ==========================================

resource logAnalyticsWorkspace 'Microsoft.OperationalInsights/workspaces@2025-02-01' = {
  name: logAnalyticsWorkspaceName
  location: location
  tags: tags
  properties: {
    sku: {
      name: 'PerGB2018'
    }
    retentionInDays: logAnalyticsRetentionDays
    features: {
      enableLogAccessUsingOnlyResourcePermissions: true
      disableLocalAuth: false
    }
    workspaceCapping: {
      dailyQuotaGb: -1  // No daily cap
    }
    publicNetworkAccessForIngestion: 'Enabled'
    publicNetworkAccessForQuery: 'Enabled'
  }
}

// ==========================================
// Application Insights
// ==========================================

resource appInsights 'Microsoft.Insights/components@2020-02-02' = {
  name: appInsightsName
  location: location
  tags: tags
  kind: 'web'
  properties: {
    Application_Type: 'web'
    WorkspaceResourceId: logAnalyticsWorkspace.id
    IngestionMode: 'LogAnalytics'
    publicNetworkAccessForIngestion: 'Enabled'
    publicNetworkAccessForQuery: 'Enabled'
    RetentionInDays: logAnalyticsRetentionDays
    DisableIpMasking: false
    DisableLocalAuth: false
  }
}

// ==========================================
// App Service Plan
// ==========================================

resource appServicePlan 'Microsoft.Web/serverfarms@2024-11-01' = {
  name: appServicePlanName
  location: location
  tags: tags
  sku: {
    name: appServicePlanSku
  }
  kind: 'app'
  properties: {
    reserved: false  // false for Windows, true for Linux
    perSiteScaling: false
    zoneRedundant: false
  }
}

// ==========================================
// App Service (Web App)
// ==========================================

resource appService 'Microsoft.Web/sites@2024-11-01' = {
  name: appServiceName
  location: location
  tags: tags
  kind: 'app'
  identity: {
    type: 'SystemAssigned'
  }
  properties: {
    serverFarmId: appServicePlan.id
    httpsOnly: true
    clientAffinityEnabled: false
    siteConfig: {
      alwaysOn: appServicePlanSku != 'F1'  // Always On not supported on Free tier
      http20Enabled: true
      minTlsVersion: '1.2'
      ftpsState: 'FtpsOnly'
      healthCheckPath: '/health'
      appSettings: [
        {
          name: 'APPINSIGHTS_INSTRUMENTATIONKEY'
          value: appInsights.properties.InstrumentationKey
        }
        {
          name: 'APPLICATIONINSIGHTS_CONNECTION_STRING'
          value: appInsights.properties.ConnectionString
        }
        {
          name: 'ApplicationInsightsAgent_EXTENSION_VERSION'
          value: '~3'
        }
        {
          name: 'XDT_MicrosoftApplicationInsights_Mode'
          value: 'Recommended'
        }
      ]
      metadata: [
        {
          name: 'CURRENT_STACK'
          value: 'dotnet'
        }
      ]
    }
  }
}

// ==========================================
// Autoscale Settings
// ==========================================

resource autoscaleSettings 'Microsoft.Insights/autoscalesettings@2022-10-01' = {
  name: '${appServicePlanName}-autoscale'
  location: location
  tags: tags
  properties: {
    enabled: !contains(['F1', 'B1', 'B2', 'B3'], appServicePlanSku)
    targetResourceUri: appServicePlan.id
    profiles: [
      {
        name: 'Default'
        capacity: {
          minimum: string(autoscaleMinCount)
          maximum: string(autoscaleMaxCount)
          default: string(autoscaleDefaultClamped)
        }
        rules: [
          {
            metricTrigger: {
              metricName: 'CpuPercentage'
              metricResourceUri: appServicePlan.id
              timeGrain: 'PT1M'
              statistic: 'Average'
              timeWindow: 'PT5M'
              timeAggregation: 'Average'
              operator: 'GreaterThan'
              threshold: cpuScaleOutThreshold
            }
            scaleAction: {
              direction: 'Increase'
              type: 'ChangeCount'
              value: '1'
              cooldown: 'PT5M'
            }
          }
          {
            metricTrigger: {
              metricName: 'CpuPercentage'
              metricResourceUri: appServicePlan.id
              timeGrain: 'PT1M'
              statistic: 'Average'
              timeWindow: 'PT5M'
              timeAggregation: 'Average'
              operator: 'LessThan'
              threshold: cpuScaleInThreshold
            }
            scaleAction: {
              direction: 'Decrease'
              type: 'ChangeCount'
              value: '1'
              cooldown: 'PT10M'
            }
          }
        ]
      }
    ]
    notifications: alertEmailAddress != '' ? [
      {
        operation: 'Scale'
        email: {
          sendToSubscriptionAdministrator: false
          sendToSubscriptionCoAdministrators: false
          customEmails: [
            alertEmailAddress
          ]
        }
      }
    ] : []
  }
}

// ==========================================
// Alert Action Group
// ==========================================

resource actionGroup 'Microsoft.Insights/actionGroups@2023-01-01' = {
  name: actionGroupName
  location: 'global'
  tags: tags
  properties: {
    enabled: true
    groupShortName: 'InfraAlert'
    emailReceivers: alertEmailAddress != '' ? [
      {
        name: 'OpsTeam'
        emailAddress: alertEmailAddress
        useCommonAlertSchema: true
      }
    ] : []
  }
}

// ==========================================
// Metric Alert Rules
// ==========================================

resource alertCpu 'Microsoft.Insights/metricAlerts@2018-03-01' = {
  name: 'alert-cpu-${appServicePlanName}'
  location: 'global'
  tags: tags
  properties: {
    severity: 2
    enabled: true
    windowSize: 'PT5M'
    evaluationFrequency: 'PT1M'
    scopes: [
      appServicePlan.id
    ]
    criteria: {
      'odata.type': 'Microsoft.Azure.Monitor.SingleResourceMultipleMetricCriteria'
      allOf: [
        {
          name: 'HighCPU'
          metricName: 'CpuPercentage'
          operator: 'GreaterThan'
          threshold: cpuAlertThreshold
          timeAggregation: 'Average'
          criterionType: 'StaticThresholdCriterion'
        }
      ]
    }
    actions: [
      {
        actionGroupId: actionGroup.id
      }
    ]
  }
}

resource alertMemory 'Microsoft.Insights/metricAlerts@2018-03-01' = {
  name: 'alert-memory-${appServicePlanName}'
  location: 'global'
  tags: tags
  properties: {
    severity: 2
    enabled: true
    windowSize: 'PT5M'
    evaluationFrequency: 'PT1M'
    scopes: [
      appServicePlan.id
    ]
    criteria: {
      'odata.type': 'Microsoft.Azure.Monitor.SingleResourceMultipleMetricCriteria'
      allOf: [
        {
          name: 'HighMemory'
          metricName: 'MemoryPercentage'
          operator: 'GreaterThan'
          threshold: memoryAlertThreshold
          timeAggregation: 'Average'
          criterionType: 'StaticThresholdCriterion'
        }
      ]
    }
    actions: [
      {
        actionGroupId: actionGroup.id
      }
    ]
  }
}

resource alertHttp5xx 'Microsoft.Insights/metricAlerts@2018-03-01' = {
  name: 'alert-http5xx-${appServiceName}'
  location: 'global'
  tags: tags
  properties: {
    severity: 2
    enabled: true
    windowSize: 'PT5M'
    evaluationFrequency: 'PT1M'
    scopes: [
      appService.id
    ]
    criteria: {
      'odata.type': 'Microsoft.Azure.Monitor.SingleResourceMultipleMetricCriteria'
      allOf: [
        {
          name: 'Http5xx'
          metricName: 'Http5xx'
          operator: 'GreaterThan'
          threshold: http5xxAlertThreshold
          timeAggregation: 'Total'
          criterionType: 'StaticThresholdCriterion'
        }
      ]
    }
    actions: [
      {
        actionGroupId: actionGroup.id
      }
    ]
  }
}

// ==========================================
// Diagnostic Settings
// ==========================================

resource appServiceDiagnostics 'Microsoft.Insights/diagnosticSettings@2021-05-01-preview' = {
  name: 'diag-${appServiceName}'
  scope: appService
  properties: {
    workspaceId: logAnalyticsWorkspace.id
    logs: [
      {
        category: 'AppServiceHTTPLogs'
        enabled: true
      }
      {
        category: 'AppServiceConsoleLogs'
        enabled: true
      }
      {
        category: 'AppServiceAppLogs'
        enabled: true
      }
      {
        category: 'AppServiceAuditLogs'
        enabled: true
      }
    ]
    metrics: [
      {
        category: 'AllMetrics'
        enabled: true
      }
    ]
  }
}

// ==========================================
// Outputs
// ==========================================

@description('The App Service Plan resource ID')
output appServicePlanId string = appServicePlan.id

@description('The App Service resource ID')
output appServiceId string = appService.id

@description('The App Service default hostname')
output appServiceDefaultHostname string = appService.properties.defaultHostName

@description('The App Service URL')
output appServiceUrl string = 'https://${appService.properties.defaultHostName}'

@description('Application Insights Instrumentation Key')
@secure()
output appInsightsInstrumentationKey string = appInsights.properties.InstrumentationKey

@description('Application Insights Connection String')
@secure()
output appInsightsConnectionString string = appInsights.properties.ConnectionString

@description('Application Insights resource ID')
output appInsightsId string = appInsights.id

@description('Log Analytics Workspace ID')
output logAnalyticsWorkspaceId string = logAnalyticsWorkspace.id

@description('Log Analytics Workspace Customer ID')
output logAnalyticsWorkspaceCustomerId string = logAnalyticsWorkspace.properties.customerId

@description('The Autoscale Settings resource ID')
output autoscaleSettingsId string = autoscaleSettings.id

@description('The Alert Action Group resource ID')
output actionGroupId string = actionGroup.id
