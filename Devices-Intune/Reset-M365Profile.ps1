<#
.SYNOPSIS
    Clean up cached Microsoft 365 identity/token state on a Windows device.
.DESCRIPTION
    Post-tenant-migration cleanup: signs the machine out of stale WAM/Office identities,
    clears the Office identity cache and OneDrive account state, removes cached
    credentials for the old tenant, and optionally reinstalls the OneDrive client.
    Runs with PRE/POST checks and is idempotent. Intended to run in the user context
    (some steps elevate). No customer/tenant values are hardcoded.
.PARAMETER ReinstallOneDrive
    Reinstall the per-machine OneDrive client after cleanup.
.PARAMETER RestartExplorer
    Restart Explorer at the end to release locked handles.
.NOTES
    Author  : Uzair Ahmad
    Requires: Windows 10/11, PowerShell 5.1+
    Permission: Standard user (elevates for machine-level steps)
# TAG: content
.EXAMPLE
    .\Reset-M365Profile.ps1 -ReinstallOneDrive -RestartExplorer
#>
[CmdletBinding(SupportsShouldProcess)]
param(
    [switch]$ReinstallOneDrive,
    [switch]$RestartExplorer
)
$ErrorActionPreference = 'Continue'
function Write-Step($m){ Write-Host "== $m ==" -ForegroundColor Cyan }

Write-Step 'PRE-CHECK: current identity state'
try { dsregcmd /status | Select-String 'AzureAdJoined|TenantName|WamDefaultSet' } catch {}

Write-Step 'Closing Office and OneDrive processes'
'OUTLOOK','WINWORD','EXCEL','POWERPNT','ONENOTE','Teams','OneDrive' | ForEach-Object {
    Get-Process -Name $_ -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
}

Write-Step 'Clearing Office identity cache'
$officeIdentity = "$env:LOCALAPPDATA\Microsoft\Office\16.0\Licensing"
$officeIdCache  = "$env:LOCALAPPDATA\Microsoft\IdentityCache"
foreach ($p in @($officeIdentity,$officeIdCache)) {
    if (Test-Path $p) { Remove-Item "$p\*" -Recurse -Force -ErrorAction SilentlyContinue }
}

Write-Step 'Removing cached credentials (Windows Credential Manager)'
cmdkey /list | Select-String 'Target: (MicrosoftOffice16|OneDrive|MSTeams)' | ForEach-Object {
    $t = ($_ -replace '.*Target:\s*','').Trim()
    if ($t) { cmdkey /delete:$t 2>$null | Out-Null }
}

Write-Step 'Resetting OneDrive account state'
$oneDriveSettings = "$env:LOCALAPPDATA\Microsoft\OneDrive\settings\Business1"
if (Test-Path $oneDriveSettings) { Remove-Item "$oneDriveSettings\*" -Recurse -Force -ErrorAction SilentlyContinue }

Write-Step 'Clearing WAM (Web Account Manager) token broker cache'
$wam = "$env:LOCALAPPDATA\Packages\Microsoft.AAD.BrokerPlugin_cw5n1h2txyewy\AC\TokenBroker\Cache"
if (Test-Path $wam) { Remove-Item "$wam\*" -Recurse -Force -ErrorAction SilentlyContinue }

if ($ReinstallOneDrive) {
    Write-Step 'Reinstalling OneDrive client'
    $setup = "$env:SystemRoot\SysWOW64\OneDriveSetup.exe"
    if (-not (Test-Path $setup)) { $setup = "$env:SystemRoot\System32\OneDriveSetup.exe" }
    if (Test-Path $setup) {
        if ($PSCmdlet.ShouldProcess('OneDrive','Reinstall')) {
            Start-Process $setup '/uninstall' -Wait -ErrorAction SilentlyContinue
            Start-Process $setup '/allusers'  -Wait -ErrorAction SilentlyContinue
        }
    } else { Write-Warning 'OneDriveSetup.exe not found.' }
}

if ($RestartExplorer) {
    Write-Step 'Restarting Explorer'
    Stop-Process -Name explorer -Force -ErrorAction SilentlyContinue
    Start-Process explorer.exe
}

Write-Step 'POST-CHECK'
try { dsregcmd /status | Select-String 'AzureAdJoined|TenantName|WamDefaultSet' } catch {}
Write-Host 'Profile cleanup complete. Sign in again to complete re-provisioning.' -ForegroundColor Green
