<#
.SYNOPSIS
    Re-point a Hybrid Azure AD Joined device to a new tenant and force re-registration.
.DESCRIPTION
    Writes the client-side CDJ/AAD tenant override, reads current device registration
    state via dsregcmd, leaves the old tenant registration (keeping on-prem domain
    join), refreshes policy, joins the target tenant, and verifies the result.
    Intended to run as SYSTEM (e.g. GPO scheduled task).
.PARAMETER TargetTenantId
    Target Entra ID tenant GUID.
.PARAMETER TargetTenantName
    Target tenant domain (e.g. contoso.onmicrosoft.com).
.NOTES
    Author  : Uzair Ahmad
    Requires: Windows domain-joined device, run as SYSTEM/Administrator
    Permission: Local Administrator / SYSTEM
# TAG: content
.EXAMPLE
    .\Set-HybridJoinTenant.ps1 -TargetTenantId '<tenant-guid>' -TargetTenantName 'contoso.onmicrosoft.com'
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory)][ValidatePattern('^[0-9a-fA-F-]{36}$')][string]$TargetTenantId,
    [Parameter(Mandatory)][string]$TargetTenantName
)
$ErrorActionPreference = 'Stop'

# 1) Client-side SCP override (idempotent)
$baseKey = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\CDJ\AAD'
if (-not (Test-Path $baseKey)) { New-Item -Path $baseKey -Force | Out-Null }
New-ItemProperty -Path $baseKey -Name TenantId   -Value $TargetTenantId   -PropertyType String -Force | Out-Null
New-ItemProperty -Path $baseKey -Name TenantName -Value $TargetTenantName -PropertyType String -Force | Out-Null

# 2) Current registration state
$ds = dsregcmd /status
$currentTenant = ($ds | Select-String -Pattern '\s*TenantId\s*:\s*([0-9a-f-]{36})' -AllMatches).Matches.Value -replace '.*:\s*',''
Write-Host "Current Tenant: $currentTenant | Target Tenant: $TargetTenantId"
if ($currentTenant -and ($currentTenant.ToLower() -eq $TargetTenantId.ToLower())) {
    Write-Host "Already joined to target tenant. Nothing to do."; exit 0
}

# 3) Leave old tenant registration (keeps on-prem domain join)
Write-Host "Leaving old tenant registration..."
dsregcmd /leave

# 4) Refresh policy so the SCP override is visible
gpupdate /target:computer /force | Out-Null
Start-Sleep -Seconds 5

# 5) Join target tenant
Write-Host "Joining target tenant..."
dsregcmd /debug /join

# 6) Verify
$verify  = dsregcmd /status
$joined  = ($verify | Select-String -Pattern 'AzureAdJoined\s*:\s*YES').Matches.Count -gt 0
$tenant2 = ($verify | Select-String -Pattern '\s*TenantId\s*:\s*([0-9a-f-]{36})' -AllMatches).Matches.Value -replace '.*:\s*',''
Write-Host "Post-join: AzureAdJoined=$joined TenantId=$tenant2"
if ($joined -and ($tenant2.ToLower() -eq $TargetTenantId.ToLower())) {
    Write-Host "Success. Hybrid join now points to the target tenant."; exit 0
} else {
    Write-Error "Hybrid join verification failed."; exit 1
}
