<#
.SYNOPSIS
    Set usage location on users in bulk (prerequisite for licensing).
.DESCRIPTION
    Applies a two-letter usage location to each user in a CSV, or to all users missing one.
.PARAMETER UsageLocation
    Two-letter country code (e.g. 'US').
.PARAMETER CsvPath
    Optional CSV with 'UserPrincipalName'. If omitted, targets users with no location.
.NOTES
    Author  : Uzair Ahmad
    Requires: Microsoft.Graph.Users
    Scopes  : User.ReadWrite.All
# TAG: content
.EXAMPLE
    .\Set-UsageLocation.ps1 -UsageLocation US
#>
[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory)][ValidatePattern('^[A-Za-z]{2}$')][string]$UsageLocation,
    [ValidateScript({ -not $_ -or (Test-Path $_) })][string]$CsvPath
)
$ErrorActionPreference = 'Stop'
Import-Module Microsoft.Graph.Users -ErrorAction Stop
Connect-MgGraph -Scopes 'User.ReadWrite.All' -NoWelcome
$targets = if ($CsvPath) { (Import-Csv $CsvPath).UserPrincipalName }
           else { (Get-MgUser -All -Property UserPrincipalName,UsageLocation | Where-Object { -not $_.UsageLocation }).UserPrincipalName }
foreach ($upn in $targets) {
    try {
        if ($PSCmdlet.ShouldProcess($upn, "Set usage location $UsageLocation")) {
            Update-MgUser -UserId $upn -UsageLocation $UsageLocation.ToUpper()
            Write-Host "Set: $upn" -ForegroundColor Green
        }
    } catch { Write-Warning "Failed for ${upn}: $($_.Exception.Message)" }
}
Disconnect-MgGraph | Out-Null
