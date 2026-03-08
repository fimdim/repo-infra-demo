# Changelog

All notable changes to this project will be documented in this file.

## [Unreleased]

### Added
- **Autoscale settings** (`Microsoft.Insights/autoscaleSettings`) for the App Service Plan.
  - CPU-based scale-out (default threshold: 70%) and scale-in (default threshold: 30%).
  - Configurable via `enableAutoscale`, `autoscaleMinCount`, `autoscaleMaxCount`, `autoscaleDefaultCount`, `autoscaleCpuScaleOutThreshold`, and `autoscaleCpuScaleInThreshold` parameters.
  - Disabled by default (`enableAutoscale = false`) for the dev environment (Free tier SKU does not support autoscale). Set `enableAutoscale = true` and use Standard tier or higher to activate.
- **HTTP 5xx metric alert** (`Microsoft.Insights/metricAlerts`) scoped to the App Service.
  - Fires when the total HTTP 5xx count exceeds 5 in a 5-minute window (approximates the SLO threshold of < 0.5% error rate).
  - Severity 2, evaluated every 1 minute.
- **Alert action group** (`Microsoft.Insights/actionGroups`) with a configurable email receiver (`alertsEmail` parameter).
  - Update `alertsEmail` in each environment's parameter file before deploying.

### Changed
- `core-infrastructure.bicep`: accepts 8 new parameters (`enableAutoscale`, `autoscaleMinCount`, `autoscaleMaxCount`, `autoscaleDefaultCount`, `autoscaleCpuScaleOutThreshold`, `autoscaleCpuScaleInThreshold`, `alertsEmail`, `environment`).
- `main.bicep`: exposes 7 new top-level parameters with appropriate `@minValue`/`@maxValue` constraints and passes them (plus `environment`) to the core-infrastructure module.
- `main.bicepparam`: adds Autoscale & Alerting section with dev-environment defaults.

### Follow-up (from SRE Activity Report 2026-03-08)
- Review autoscale thresholds during the next load test and adjust `autoscaleCpuScaleOutThreshold`/`autoscaleCpuScaleInThreshold` as needed.
- Replace the placeholder `alertsEmail = 'ops@example.com'` with a real monitored address in each environment's parameter file.
- Monitor HTTP 5xx alert during upcoming deployment windows; update the `threshold` value if the baseline error volume changes.
