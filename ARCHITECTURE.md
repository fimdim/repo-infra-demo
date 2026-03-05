# Architecture Documentation

## Overview

This document describes the architecture of the Azure infrastructure deployed by this Bicep template.

## Architecture Diagram

```mermaid
graph TB
    subgraph "Azure Subscription"
        subgraph "Resource Group: rg-infra-demo-dev"
            LAW[Log Analytics Workspace<br/>log-infra-demo-dev]
            AI[Application Insights<br/>appi-infra-demo-dev]
            ASP[App Service Plan<br/>asp-infra-demo-dev<br/>SKU: B1]
            WA[Web App<br/>app-infra-demo-dev]
        end
    end
    
    LAW --> AI
    AI --> WA
    ASP --> WA
    
    WA -->|Telemetry| AI
    AI -->|Logs & Metrics| LAW
    
    style LAW fill:#0078d4,color:#fff
    style AI fill:#0078d4,color:#fff
    style ASP fill:#0078d4,color:#fff
    style WA fill:#0078d4,color:#fff
```

## Resource Hierarchy

```
Subscription Level
│
└─── Resource Group: rg-infra-demo-{env}
     │
     ├─── Log Analytics Workspace: log-infra-demo-{env}
     │    ├─── SKU: PerGB2018
     │    ├─── Retention: 30-730 days
     │    └─── Data Sources: Application Insights
     │
     ├─── Application Insights: appi-infra-demo-{env}
     │    ├─── Kind: web
     │    ├─── Ingestion Mode: LogAnalytics
     │    ├─── Workspace: → Log Analytics Workspace
     │    └─── Features: APM, Live Metrics, Availability Tests
     │
     ├─── App Service Plan: asp-infra-demo-{env}
     │    ├─── SKU: F1/B1/S1/P1v2/P1v3
     │    ├─── OS: Windows (Linux optional)
     │    └─── Scaling: Manual/Auto
     │
     └─── App Service: app-infra-demo-{env}
          ├─── Kind: app (web)
          ├─── Identity: System-assigned managed identity
          ├─── Plan: → App Service Plan
          ├─── Monitoring: → Application Insights
          ├─── Runtime: .NET (configurable)
          ├─── HTTPS: Enforced
          ├─── TLS: 1.2 minimum
          └─── Features:
               ├─── Always On (if not Free tier)
               ├─── HTTP/2
               ├─── Health Check: /health
               └─── Auto-instrumentation with Application Insights
```

## Data Flow

### Application Telemetry Flow

```mermaid
sequenceDiagram
    participant User
    participant WebApp as Web App
    participant AppInsights as Application Insights
    participant LogAnalytics as Log Analytics
    
    User->>WebApp: HTTP Request
    WebApp->>AppInsights: Send Telemetry (SDK/Auto)
    WebApp->>User: HTTP Response
    AppInsights->>LogAnalytics: Store Data
    
    Note over AppInsights,LogAnalytics: Data includes:<br/>- Requests<br/>- Dependencies<br/>- Exceptions<br/>- Custom Events<br/>- Metrics
```

### Monitoring & Diagnostics Flow

```mermaid
graph LR
    A[Web App] -->|App Traces| B[App Insights]
    A -->|Platform Logs| C[Log Analytics]
    B -->|Telemetry Data| C
    C -->|Analysis| D[Dashboards]
    C -->|Alerts| E[Notifications]
    
    style A fill:#0078d4,color:#fff
    style B fill:#0078d4,color:#fff
    style C fill:#0078d4,color:#fff
```

## Security Architecture

### Identity & Access

```mermaid
graph TB
    subgraph "App Service"
        SMI[System-assigned<br/>Managed Identity]
    end
    
    subgraph "Azure Resources"
        KV[Key Vault<br/>optional]
        SQL[SQL Database<br/>optional]
        Storage[Storage Account<br/>optional]
    end
    
    SMI -->|AAD Auth| KV
    SMI -->|AAD Auth| SQL
    SMI -->|AAD Auth| Storage
    
    style SMI fill:#00a651,color:#fff
    style KV fill:#0078d4,color:#fff
    style SQL fill:#0078d4,color:#fff
    style Storage fill:#0078d4,color:#fff
```

### Network Security

- **HTTPS Only**: All HTTP requests redirected to HTTPS
- **TLS 1.2+**: Minimum TLS version enforced
- **FTPS Only**: Secure file transfer protocol
- **IP Restrictions**: Configurable (not set by default)
- **Private Endpoints**: Configurable (not set by default)

### Authentication Flow

```mermaid
sequenceDiagram
    participant Client
    participant AppService
    participant AAD as Azure AD<br/>(optional)
    participant AppInsights
    
    Client->>AppService: HTTPS Request
    alt AAD Auth Enabled
        AppService->>AAD: Validate Token
        AAD->>AppService: Token Valid
    end
    AppService->>AppInsights: Log Request
    AppService->>Client: Response
```

## Deployment Architecture

### Bicep Template Structure

```
infra/main.bicep (Resource Group Scope)
    └─── Module: infra/modules/core-infrastructure.bicep
         ├─── Log Analytics Workspace
         ├─── Application Insights
         ├─── App Service Plan
         └─── App Service
```

### Deployment Flow

```mermaid
graph TD
    A[Start Deployment] --> B{Validate Bicep}
    B -->|Invalid| C[Show Errors]
    B -->|Valid| D[Ensure Resource Group Exists]
    D --> E[Deploy Log Analytics]
    E --> F[Deploy App Insights]
    F --> G[Deploy App Service Plan]
    G --> H[Deploy App Service]
    H --> I[Configure App Settings]
    I --> J[Enable Monitoring]
    J --> K[Deployment Complete]
    
    style A fill:#00a651,color:#fff
    style K fill:#00a651,color:#fff
    style C fill:#d13438,color:#fff
```

## Scalability Considerations

### Vertical Scaling (Scale Up)

| Tier | vCPU | RAM | Use Case |
|------|------|-----|----------|
| F1 (Free) | Shared | 1 GB | Development/Testing |
| B1 (Basic) | 1 | 1.75 GB | Small apps |
| S1 (Standard) | 1 | 1.75 GB | Production apps |
| P1v3 (Premium) | 2 | 8 GB | High-performance apps |

### Horizontal Scaling (Scale Out)

- **Manual Scaling**: Configured in App Service Plan
- **Auto-scaling**: Based on metrics (CPU, memory, custom)
- **Zone Redundancy**: Available in Premium tiers

### Application Insights Scalability

- **Ingestion Rate**: Up to 32,000 events/sec
- **Data Retention**: 30-730 days (configurable)
- **Sampling**: Adaptive sampling enabled by default
- **Daily Cap**: Configurable to control costs

## High Availability

### App Service

- **SLA**: 99.95% (Standard and above)
- **Multiple Instances**: Horizontal scaling
- **Health Checks**: `/health` endpoint monitoring
- **Auto-heal**: Configurable rules

### Application Insights

- **SLA**: 99.9%
- **Global Availability**: Multiple regions
- **Data Redundancy**: Built-in replication

### Log Analytics

- **SLA**: 99.9%
- **Data Replication**: Automatic
- **Backup**: Built-in

## Disaster Recovery

### Backup Strategy

- **App Service**:
  - Automated backups (Standard tier+)
  - Configurable retention
  - Point-in-time restore

- **Application Insights**:
  - Continuous export to Storage
  - Long-term retention in Log Analytics

### Recovery Objectives

- **RTO (Recovery Time Objective)**: < 1 hour
- **RPO (Recovery Point Objective)**: < 15 minutes

## Cost Optimization

### Resource Costs (Approximate Monthly)

| Resource | SKU | Cost (USD) |
|----------|-----|------------|
| App Service Plan | B1 | ~$13 |
| App Service Plan | S1 | ~$70 |
| App Service Plan | P1v3 | ~$125 |
| Application Insights | Pay-as-you-go | ~$5-50 (depends on usage) |
| Log Analytics | Per GB | ~$2.30/GB |

### Cost Optimization Tips

1. **Right-size App Service Plan**: Start with Basic, scale as needed
2. **Enable Application Insights Sampling**: Reduce ingestion costs
3. **Set Log Retention Appropriately**: Balance compliance vs. cost
4. **Use Auto-scaling**: Scale down during low-traffic periods
5. **Monitor Daily Cap**: Prevent unexpected costs

## Monitoring & Observability

### Key Metrics to Monitor

#### Application Insights

- **Availability**: Success rate, response time
- **Performance**: Page load time, server response time
- **Failures**: Exception rate, failed requests
- **Usage**: Active users, page views, sessions

#### App Service

- **CPU Percentage**: Alert if > 80%
- **Memory Percentage**: Alert if > 80%
- **HTTP Queue Length**: Alert if > 100
- **Response Time**: Alert if > 2s

### Logging Strategy

```mermaid
graph LR
    A[Application Logs] --> D[Log Analytics]
    B[Platform Logs] --> D
    C[App Insights Traces] --> D
    D --> E[KQL Queries]
    D --> F[Dashboards]
    D --> G[Alerts]
    
    style D fill:#0078d4,color:#fff
```

## Integration Points

### Future Enhancements

1. **Azure Key Vault**: Secrets management
2. **Azure SQL Database**: Data persistence
3. **Azure Storage**: File storage
4. **Azure CDN**: Content delivery
5. **Azure Front Door**: Global load balancing
6. **Application Gateway**: Regional load balancing
7. **Azure DevOps**: CI/CD pipelines
8. **GitHub Actions**: CI/CD automation (included)

### Extensibility

The modular Bicep structure allows easy extension:

```bicep
// Add new module
module database 'modules/database.bicep' = {
  name: 'database-deployment'
  params: {
    // parameters
  }
}
```

## Compliance & Governance

### Resource Tagging Strategy

- **Environment**: Identifies deployment environment
- **ManagedBy**: Indicates infrastructure management tool
- **Project**: Associates resources with project
- **CostCenter**: For cost allocation
- **Owner**: Identifies responsible team

### Azure Policy Integration

Recommended policies:
- Enforce HTTPS only
- Require minimum TLS version
- Enforce managed identity usage
- Require diagnostic settings
- Enforce resource tagging

## References

- [Azure Well-Architected Framework](https://learn.microsoft.com/azure/architecture/framework/)
- [App Service Best Practices](https://learn.microsoft.com/azure/app-service/app-service-best-practices)
- [Application Insights Best Practices](https://learn.microsoft.com/azure/azure-monitor/app/app-insights-overview)

---

**Last Updated**: March 5, 2026
