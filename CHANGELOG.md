# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/).

## [Unreleased]

### Added
- `.github/dependabot.yml` – Dependabot configuration to automatically open
  dependency-update PRs for GitHub Actions on a weekly Monday schedule,
  addressing the "2 low-risk dependency updates pending" finding in the
  2026-03-06 SRE activity report.
- `.github/workflows/latency-watch.yml` – Scheduled workflow that queries
  Azure Monitor every 15 minutes during the 09:00–12:00 UTC peak window
  (Monday–Friday) and opens a GitHub issue labelled `latency-alert` when
  average response time exceeds 500 ms, per SRE recommendation to keep
  latency watch during peak hours.
- `.github/workflows/load-test.yml` – Weekly (Monday 08:00 UTC) GitHub
  Actions workflow that runs Azure Load Testing Scenario B against
  `app-infra-demo-dev.azurewebsites.net`, opens a `load-test-failure` issue
  on SLO violation (p95 > 500 ms or error rate > 1%), and fails the
  workflow run accordingly.
- `tests/load/scenario-b.jmx` – JMeter test plan for Scenario B: ramps to
  50 virtual users over 2 minutes, holds for 5 minutes, covers `/` and
  `/health` endpoints.
- `tests/load/config.yaml` – Azure Load Testing configuration wiring
  `scenario-b.jmx` with failure criteria aligned to the SRE SLOs.
