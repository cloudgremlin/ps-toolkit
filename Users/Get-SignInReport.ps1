<#
.SYNOPSIS
    Export recent interactive sign-in logs to CSV.
.DESCRIPTION
    Pulls Entra ID sign-in logs for the last N days and exports user, app, status,
    IP, and location.
.PARAMETER Days
    Look-back window in days (default 7).
.PARAMETER OutputPath
    Directory for the report. Defaults to Downloads.
.NOTES
    Author  : Uzair Ahmad
    Requires: Microsoft.Graph.Reports
    Scopes  : AuditLog.Read.All, Directory.Read.All
# TAG: content
.EXAMPLE
    .\Get-SignInReport.ps1 -Days 14
#>
[CmdletBinding()]
param(
    [int]$Days = 7,
    [string]$OutputPath = (Join-Path $env:USERPROFILE 'Downloads')
)
$ErrorActionPreference = 'Stop'
Import-Module Microsoft.Graph.Reports -ErrorAction Stop
Connect-MgGraph -Scopes 'AuditLog.Read.All','Directory.Read.All' -NoWelcome
if (-not (Test-Path $OutputPath)) { New-Item -ItemType Directory -Path $OutputPath -Force | Out-Null }
$since = (Get-Date).AddDays(-$Days).ToString('yyyy-MM-ddTHH:mm:ssZ')
$report = Get-MgAuditLogSignIn -Filter "createdDateTime ge $since" -All |
    Select-Object CreatedDateTime, UserPrincipalName, AppDisplayName,
        @{n='Status';e={$_.Status.ErrorCode}}, IpAddress,
        @{n='City';e={$_.Location.City}}, @{n='Country';e={$_.Location.CountryOrRegion}}
$out = Join-Path $OutputPath "SignIn_Report_$((Get-Date).ToString('yyyyMMdd_HHmm')).csv"
$report | Export-Csv $out -NoTypeInformation -Encoding UTF8
Write-Host "Saved $($report.Count) rows to $out" -ForegroundColor Green
Disconnect-MgGraph | Out-Null
