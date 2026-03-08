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

@description('Whether to enable CPU-based autoscale for the App Service Plan')
param enableAutoscale bool

@description('Minimum number of App Service Plan instances when autoscale is enabled')
param autoscaleMinCount int

@description('Maximum number of App Service Plan instances when autoscale is enabled')
param autoscaleMaxCount int

@description('Default number of App Service Plan instances when autoscale is enabled')
param autoscaleDefaultCount int

@description('CPU percentage threshold to trigger scale-out')
param autoscaleCpuScaleOutThreshold int

@description('CPU percentage threshold to trigger scale-in')
param autoscaleCpuScaleInThreshold int

@description('Email address to receive infrastructure alerts')
param alertsEmail string

@description('Environment name used for resource naming (e.g., dev, staging, prod)')
param environment string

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
// Alert Action Group
// ==========================================

resource alertActionGroup 'Microsoft.Insights/actionGroups@2023-01-01' = {
  name: 'ag-infra-demo-${environment}'
  location: 'global'
  tags: tags
  properties: {
    groupShortName: 'infraOps'
    enabled: true
    emailReceivers: [
      {
        name: 'OpsEmailReceiver'
        emailAddress: alertsEmail
        useCommonAlertSchema: true
      }
    ]
  }
}

// ==========================================
// Autoscale Settings
// ==========================================

resource autoscaleSettings 'Microsoft.Insights/autoscaleSettings@2022-10-01' = if (enableAutoscale) {
  name: 'autoscale-infra-demo-${environment}'
  location: location
  tags: tags
  properties: {
    targetResourceUri: appServicePlan.id
    enabled: enableAutoscale
    profiles: [
      {
        name: 'CPU-based autoscale'
        capacity: {
          minimum: string(autoscaleMinCount)
          maximum: string(autoscaleMaxCount)
          default: string(autoscaleDefaultCount)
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
              threshold: autoscaleCpuScaleOutThreshold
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
              threshold: autoscaleCpuScaleInThreshold
            }
            scaleAction: {
              direction: 'Decrease'
              type: 'ChangeCount'
              value: '1'
              cooldown: 'PT5M'
            }
          }
        ]
      }
    ]
    notifications: []
  }
}

// ==========================================
// HTTP 5xx Metric Alert
// ==========================================

resource http5xxAlert 'Microsoft.Insights/metricAlerts@2018-03-01' = {
  name: 'alert-http5xx-infra-demo-${environment}'
  location: 'global'
  tags: tags
  properties: {
    description: 'Fires when HTTP 5xx total count exceeds 5 in a 5-minute window (approximates the SLO threshold of <0.5% error rate at normal load)'
    severity: 2
    enabled: true
    scopes: [appService.id]
    evaluationFrequency: 'PT1M'
    windowSize: 'PT5M'
    criteria: {
      'odata.type': 'Microsoft.Azure.Monitor.SingleResourceMultipleMetricCriteria'
      allOf: [
        {
          name: 'Http5xxRate'
          metricName: 'Http5xx'
          metricNamespace: 'Microsoft.Web/sites'
          operator: 'GreaterThan'
          threshold: 5
          timeAggregation: 'Total'
          criterionType: 'StaticThresholdCriterion'
        }
      ]
    }
    actions: [
      {
        actionGroupId: alertActionGroup.id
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

@description('Autoscale settings resource ID (empty string when autoscale is disabled)')
output autoscaleSettingsId string = enableAutoscale ? autoscaleSettings.id : ''

@description('HTTP 5xx alert rule resource ID')
output http5xxAlertId string = http5xxAlert.id

@description('Alert action group resource ID')
output alertActionGroupId string = alertActionGroup.id
