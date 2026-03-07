# Changelog

All notable changes to this infrastructure project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/).

## [Unreleased]

### Added

- **Autoscale settings** (`Microsoft.Insights/autoscalesettings@2022-10-01`) for the App Service Plan.
  - Scale-out: CPU > 70% sustained for 5 minutes → add 1 instance (5-minute cooldown).
  - Scale-in: CPU < 25% sustained for 5 minutes → remove 1 instance (10-minute cooldown).
  - Enabled only on Standard/Premium tiers (F1/B1/B2/B3 tiers have `enabled: false`).
  - Configurable via new parameters: `autoscaleMinCount`, `autoscaleMaxCount`, `autoscaleDefaultCount`, `cpuScaleOutThreshold`, `cpuScaleInThreshold`.

- **Alert Action Group** (`Microsoft.Insights/actionGroups@2023-01-01`) named `ag-infra-demo`.
  - Optionally routes alerts to an email address via the new `alertEmailAddress` parameter.

- **Metric alert rules** (`Microsoft.Insights/metricAlerts@2018-03-01`):
  - **CPU alert**: fires when `CpuPercentage` (App Service Plan) exceeds `cpuAlertThreshold` (default 80%) over a 5-minute window.
  - **Memory alert**: fires when `MemoryPercentage` (App Service Plan) exceeds `memoryAlertThreshold` (default 85%) over a 5-minute window.
  - **HTTP 5xx alert**: fires when `Http5xx` count on the App Service exceeds `http5xxAlertThreshold` (default 1) over a 5-minute window, supporting the SLO error-rate watch requirement.

- **Diagnostic settings** (`Microsoft.Insights/diagnosticSettings@2021-05-01-preview`) for the App Service.
  - Streams `AppServiceHTTPLogs`, `AppServiceConsoleLogs`, `AppServiceAppLogs`, and `AppServiceAuditLogs` to the Log Analytics Workspace.
  - Streams `AllMetrics` to the Log Analytics Workspace.

- New parameters in `infra/main.bicep` and `infra/modules/core-infrastructure.bicep`:
  `autoscaleMinCount`, `autoscaleMaxCount`, `autoscaleDefaultCount`, `cpuScaleOutThreshold`,
  `cpuScaleInThreshold`, `cpuAlertThreshold`, `memoryAlertThreshold`, `http5xxAlertThreshold`,
  `alertEmailAddress`.

- New outputs in `infra/main.bicep`:
  - `autoscaleSettingsId` — resource ID of the autoscale settings.
  - `actionGroupId` — resource ID of the alert action group.

- `infra/main.bicepparam` updated with an `// Autoscale & Alerting` section setting dev-environment defaults.

### Context

These changes address the follow-ups from the Azure SRE Activity Report (2026-03-07):
- **SRE-reported peaks**: CPU avg 43% (peak 68%), Memory avg 55% (peak 74%).
- **Recommendation 1**: Maintain current autoscale thresholds; review during next load test → autoscale settings are now codified in IaC.
- **Recommendation 2**: Keep error-rate watch during next deployment window → HTTP 5xx metric alert with action group notifications.
- **Action noted in report**: "Verified autoscale signals" → autoscale is now managed as infrastructure-as-code rather than a manual portal configuration.
