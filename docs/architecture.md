# JML Automation Architecture

```mermaid
flowchart LR
    HR[HRIS / CSV Feed<br/>mock_hr_feed.csv] --> PS[PowerShell Script<br/>Invoke-JMLProvisioning.ps1]
    PS --> MODE{Mode Flag}
    MODE -->|Default Dry-Run| LOG[Console / Audit Output<br/>screenshots/]
    MODE -->|-ExecuteLive| GRAPH[Microsoft Graph API]
    GRAPH --> ENTRA[Microsoft Entra ID]
    ENTRA --> RBAC[Department RBAC Groups<br/>SG-Engineering / Finance / IT / Security]
    ENTRA --> REVOKE[Terminated Users:<br/>Disable + Revoke Sessions]
