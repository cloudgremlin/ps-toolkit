<#
.SYNOPSIS
    Run a unified audit log search over a date range and export results.
.DESCRIPTION
    Queries the Microsoft Purview unified audit log for specified operations between
    two dates and exports parsed results to CSV.
.PARAMETER StartDate
    Start date (yyyy-MM-dd).
.PARAMETER EndDate
    End date (yyyy-MM-dd).
.PARAMETER Operations
    One or more operations (e.g. New-TransportRule, Set-Mailbox). Optional.
.PARAMETER OutputPath
    Directory for the report. Defaults to Downloads.
.NOTES
    Author  : Uzair Ahmad
    Requires: ExchangeOnlineManagement (Connect-IPPSSession)
    Permission: Compliance Administrator / Audit Logs role
# TAG: content
.EXAMPLE
    .\Search-AuditLog.ps1 -StartDate 2026-01-01 -EndDate 2026-06-30 -Operations New-TransportRule,Set-TransportRule
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory)][datetime]$StartDate,
    [Parameter(Mandatory)][datetime]$EndDate,
    [string[]]$Operations,
    [string]$OutputPath = (Join-Path $env:USERPROFILE 'Downloads')
)
$ErrorActionPreference = 'Stop'
Import-Module ExchangeOnlineManagement -ErrorAction Stop
Connect-IPPSSession | Out-Null
if (-not (Test-Path $OutputPath)) { New-Item -ItemType Directory -Path $OutputPath -Force | Out-Null }
$params = @{ StartDate = $StartDate; EndDate = $EndDate; ResultSize = 5000 }
if ($Operations) { $params['Operations'] = $Operations }
$results = Search-UnifiedAuditLog @params |
    Select-Object CreationDate, UserIds, Operations,
        @{n='Detail';e={($_.AuditData | ConvertFrom-Json).ObjectId}}
$out = Join-Path $OutputPath "AuditLog_$((Get-Date).ToString('yyyyMMdd_HHmm')).csv"
$results | Export-Csv $out -NoTypeInformation -Encoding UTF8
Write-Host "Saved $($results.Count) rows to $out" -ForegroundColor Green
