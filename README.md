# Cloud IAM Automation Lab (Entra ID & Microsoft Graph)

## Objective
Automates the **Joiner-Mover-Leaver (JML)** identity lifecycle using synthetic HR data, PowerShell, and Microsoft Graph / Entra ID to reduce manual provisioning errors and enforce Role-Based Access Control (RBAC) with least privilege.

## Stack
- Microsoft Entra ID (Developer Tenant)
- PowerShell & Microsoft Graph SDK
- Git / GitHub (SSH Ed25519 + 2FA)

## Repository Structure
- `scripts/` — Onboarding, RBAC group assignment, and offboarding automation scripts
- `data/` — Synthetic HR feed (`mock_hr_feed.csv`) with zero real PII
- `docs/` — Architecture diagrams and troubleshooting notes
- `screenshots/` — Sanitized test outputs and audit logs

## Security Hygiene
- Strict `.gitignore` blocking secrets, keys, and production CSVs
- All user data is synthetic; no real credentials or tenant IDs are committed
- Least-privilege RBAC group mapping for every department

## Status
- [x] Repo initialized with SSH auth & security `.gitignore`
- [x] Synthetic HR feed created
- [ ] PowerShell JML provisioning script
- [ ] Entra ID test run & sanitized screenshots
- [ ] Architecture diagram (`docs/`)
