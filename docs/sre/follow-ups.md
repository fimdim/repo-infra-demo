# Azure SRE Follow-up Tasks

Tracking file for action items and follow-ups derived from the daily Azure SRE Activity Reports.

**Resource:** `/subscriptions/aac3a2a1-dc49-429f-9d63-cc3d1976344a/resourceGroups/rg-infra-demo-dev/providers/Microsoft.Web/sites/app-infra-demo-dev`

---

## Open Tasks

### [FOLLOW-UP-001] Watch p99 Latency Regression

| Field | Value |
|---|---|
| **Source report** | [2026-03-05](reports/2026-03-05.md) |
| **Priority** | High |
| **Status** | Open |
| **Owner** | — |
| **Due** | — |

**Description:**  
p99 latency regressed +7% vs 7-day baseline (540 ms). Suspected root cause: GC allocation spikes in the worker process. Monitor during peak window and capture a GC/perf trace if regression persists.

**Acceptance criteria:**
- [ ] p99 returns within ≤2% of 7-day baseline for 3 consecutive peak windows
- [ ] GC allocation profile reviewed; hotspots identified or ruled out

---

### [FOLLOW-UP-002] Validate and Tune Autoscale Rules

| Field | Value |
|---|---|
| **Source report** | [2026-03-05](reports/2026-03-05.md) |
| **Priority** | High |
| **Status** | Open |
| **Owner** | — |
| **Due** | — |

**Description:**  
Transient 5xx spike at 06:15 UTC was correlated with cold starts following nightly scale-in around 05:45–06:15 UTC. Autoscale rules should be smoothed to avoid aggressive scale-in during this window.

**Acceptance criteria:**
- [ ] Autoscale scale-in rule reviewed; cooldown period or minimum instance floor adjusted for 05:00–07:00 UTC window
- [ ] No cold-start-induced 5xx spike observed for 5 consecutive mornings after change

---

### [FOLLOW-UP-003] Implement Pre-warm Ping on Deploy

| Field | Value |
|---|---|
| **Source report** | [2026-03-05](reports/2026-03-05.md) |
| **Priority** | Medium |
| **Status** | Open |
| **Owner** | — |
| **Due** | — |

**Description:**  
Cold start count (7 in 24 h; baseline 3–5) elevated. Adding a pre-warm ping step to the deployment pipeline will warm up new instances before traffic is routed to them.

**Acceptance criteria:**
- [ ] Deployment pipeline (`/api/health` or staging slot swap) includes a pre-warm probe step
- [ ] Cold start count returns to baseline (3–5 / 24 h) after rollout
- [ ] Startup probe results logged and verified in deployment output

---

### [FOLLOW-UP-004] Capture 2-hour GC/Perf Trace During Peak Window

| Field | Value |
|---|---|
| **Source report** | [2026-03-05](reports/2026-03-05.md) |
| **Priority** | Medium |
| **Status** | Open |
| **Owner** | — |
| **Due** | — |

**Description:**  
Schedule a 2-hour GC/perf trace capture during the peak window (~10:00–12:00 UTC) to identify GC allocation hotspots linked to the p99 latency regression.

**Acceptance criteria:**
- [ ] Trace collected and stored (App Service Diagnose & Solve / Application Insights Profiler or equivalent)
- [ ] Findings documented; optimization PR or issue opened if hotspot found

---

### [FOLLOW-UP-005] Tighten 5xx Alert Threshold with Runbook Link

| Field | Value |
|---|---|
| **Source report** | [2026-03-05](reports/2026-03-05.md) |
| **Priority** | Low |
| **Status** | Open |
| **Owner** | — |
| **Due** | — |

**Description:**  
Current alert `AZMON-APP-ERRRATE` fired at warning level for 6 minutes. Proposed: tighten to trigger at 5xx > 1% for > 5 min, and include a runbook link in the alert description to speed up on-call response.

**Acceptance criteria:**
- [ ] Alert rule updated: threshold ≥ 1% 5xx rate sustained for > 5 min
- [ ] Alert description includes runbook URL
- [ ] Change verified in Azure Monitor alert configuration

---

## Closed Tasks

_No closed tasks yet._

---

## Report Index

| Date | Report | Status |
|---|---|---|
| 2026-03-05 | [2026-03-05.md](reports/2026-03-05.md) | Reviewed — 5 follow-ups opened |
