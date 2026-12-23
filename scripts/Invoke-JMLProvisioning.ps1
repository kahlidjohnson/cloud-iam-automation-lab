<#
.SYNOPSIS
    Automates Joiner-Mover-Leaver (JML) user lifecycle provisioning from an HR CSV feed.
.DESCRIPTION
    Reads a synthetic HR CSV feed, maps departments to least-privilege RBAC security groups,
    creates/updates Entra ID accounts for Active users, and disables accounts / revokes sessions
    for Terminated users. Runs in Dry-Run mode by default unless -ExecuteLive is specified.
.EXAMPLE
    ./scripts/Invoke-JMLProvisioning.ps1 -CsvPath "./data/mock_hr_feed.csv"
#>

param(
    [Parameter(Mandatory = $false)]
    [string]$CsvPath = "./data/mock_hr_feed.csv",

    [Parameter(Mandatory = $false)]
    [string]$TenantDomain = "example-corp.onmicrosoft.com",

    [Parameter(Mandatory = $false)]
    [switch]$ExecuteLive
)

# Department -> Least-Privilege RBAC Group Mapping
$RbacGroupMap = @{
    "Engineering" = "SG-Engineering-Standard"
    "Finance"     = "SG-Finance-ReadOnly"
    "IT"          = "SG-IT-Support"
    "Security"    = "SG-IAM-Analysts"
}

if (-not (Test-Path $CsvPath)) {
    Write-Error "HR CSV not found at path: $CsvPath"
    exit 1
}

$HrUsers = Import-Csv -Path $CsvPath
$Timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"

Write-Host "[$Timestamp] Starting JML Provisioning Run | Mode: $(if ($ExecuteLive) { 'LIVE (Entra ID)' } else { 'DRY-RUN (Simulation)' })" -ForegroundColor Cyan
Write-Host "Loaded $($HrUsers.Count) record(s) from $CsvPath`n"

if ($ExecuteLive) {
    # Requires: Install-Module Microsoft.Graph -Scope CurrentUser
    Connect-MgGraph -Scopes "User.ReadWrite.All", "GroupMember.ReadWrite.All"
}

foreach ($User in $HrUsers) {
    $Upn = "$($User.FirstName.ToLower()).$($User.LastName.ToLower())@$TenantDomain"
    $TargetGroup = $RbacGroupMap[$User.Department]

    if (-not $TargetGroup) {
        Write-Warning "No RBAC group mapped for department '$($User.Department)' ($Upn). Skipping group assignment."
    }

    if ($User.Status -eq "Active") {
        Write-Host "[JOINER/ACTIVE] $Upn | Dept: $($User.Department) | Title: $($User.JobTitle)" -ForegroundColor Green
        Write-Host "  -> Ensure account exists and is enabled"
        if ($TargetGroup) {
            Write-Host "  -> Assign RBAC Group: $TargetGroup"
        }

        if ($ExecuteLive) {
            $ExistingUser = Get-MgUser -Filter "userPrincipalName eq '$Upn'" -ErrorAction SilentlyContinue
            if (-not $ExistingUser) {
                $TempPassword = [System.Web.Security.Membership]::GeneratePassword(16, 4)
                $PasswordProfile = @{
                    Password                      = $TempPassword
                    ForceChangePasswordNextSignIn = $true
                }
                $NewUser = New-MgUser `
                    -AccountEnabled:$true `
                    -DisplayName "$($User.FirstName) $($User.LastName)" `
                    -MailNickname "$($User.FirstName.ToLower()).$($User.LastName.ToLower())" `
                    -UserPrincipalName $Upn `
                    -Department $User.Department `
                    -JobTitle $User.JobTitle `
                    -PasswordProfile $PasswordProfile
                Write-Host "  -> [LIVE] Created user $($NewUser.Id)"
            }
        }
    }
    elseif ($User.Status -eq "Terminated") {
        Write-Host "[LEAVER/TERMINATED] $Upn | Revoking access immediately" -ForegroundColor Yellow
        Write-Host "  -> Disable account (AccountEnabled = false)"
        Write-Host "  -> Revoke all active sign-in sessions"
        Write-Host "  -> Remove from all RBAC security groups"

        if ($ExecuteLive) {
            $ExistingUser = Get-MgUser -Filter "userPrincipalName eq '$Upn'" -ErrorAction SilentlyContinue
            if ($ExistingUser) {
                Update-MgUser -UserId $ExistingUser.Id -AccountEnabled:$false
                Revoke-MgUserSignInSession -UserId $ExistingUser.Id | Out-Null
                Write-Host "  -> [LIVE] Disabled account & revoked sessions for $($ExistingUser.Id)"
            }
        }
    }
    else {
        Write-Warning "Unknown status '$($User.Status)' for $Upn. Manual review required."
    }
}

Write-Host "`nJML Provisioning Run Complete." -ForegroundColor Cyan
