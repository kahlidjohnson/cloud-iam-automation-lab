# Cloud IAM Automation Lab (Entra ID & Microsoft Graph)

## Objective
Automates the **Joiner-Mover-Leaver (JML)** identity lifecycle using synthetic HR data, PowerShell, and Microsoft Graph / Entra ID to reduce manual provisioning errors and enforce Role-Based Access Control (RBAC) with least privilege.

## Stack
- Microsoft Entra ID (Developer Tenant)
- PowerShell (`pwsh` / `pwsh-preview`) & Microsoft Graph SDK
- Git / GitHub (SSH Ed25519 + 2FA)

## Repository Structure
- `scripts/` — Onboarding, RBAC group assignment, and offboarding automation scripts
- `data/` — Synthetic HR feed (`mock_hr_feed.csv`) with zero real PII
- `docs/` — Architecture diagrams (`architecture.md`) and design notes
- `screenshots/` — Sanitized dry-run test outputs and audit logs

## Security Hygiene
- Strict `.gitignore` blocking secrets, keys, and production CSVs
- All user data is synthetic; no real credentials or tenant IDs are committed
- Least-privilege RBAC group mapping for every department
- Dry-run behavior by default (`-ExecuteLive` required for tenant mutations)

## Verification
- Executed local dry-run against `data/mock_hr_feed.csv` and saved output under `screenshots/`.
- Confirmed `Active` users map to department RBAC groups and `Terminated` users trigger account disable + session revocation steps.

## Status
- [x] Repo initialized with SSH auth & security `.gitignore`
- [x] Synthetic HR feed created
- [x] PowerShell JML provisioning script
- [x] Entra ID / local dry-run test & sanitized outputs
- [x] Architecture diagram (`docs/`)
