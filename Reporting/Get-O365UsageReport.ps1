<#
.SYNOPSIS
    Export Microsoft 365 activation and per-service usage summary.
.DESCRIPTION
    Uses Graph reporting endpoints to export Office activation counts and mailbox/
    OneDrive/Teams usage summaries to CSV.
.PARAMETER Period
    Reporting period in days: 7, 30, 90, or 180. Default 30.
.PARAMETER OutputPath
    Directory for the reports. Defaults to Downloads.
.NOTES
    Author  : Uzair Ahmad
    Requires: Microsoft.Graph.Reports
    Scopes  : Reports.Read.All
# TAG: content
.EXAMPLE
    .\Get-O365UsageReport.ps1 -Period 90
#>
[CmdletBinding()]
param(
    [ValidateSet('7','30','90','180')][string]$Period = '30',
    [string]$OutputPath = (Join-Path $env:USERPROFILE 'Downloads')
)
$ErrorActionPreference = 'Stop'
Import-Module Microsoft.Graph.Reports -ErrorAction Stop
Connect-MgGraph -Scopes 'Reports.Read.All' -NoWelcome
if (-not (Test-Path $OutputPath)) { New-Item -ItemType Directory -Path $OutputPath -Force | Out-Null }
$stamp = (Get-Date).ToString('yyyyMMdd_HHmm')
Get-MgReportOffice365ActiveUserDetail -Period "D$Period" -OutFile (Join-Path $OutputPath "ActiveUsers_$stamp.csv")
Get-MgReportMailboxUsageDetail       -Period "D$Period" -OutFile (Join-Path $OutputPath "MailboxUsage_$stamp.csv")
Get-MgReportOneDriveUsageAccountDetail -Period "D$Period" -OutFile (Join-Path $OutputPath "OneDriveUsage_$stamp.csv")
Write-Host "Usage reports (D$Period) saved to $OutputPath" -ForegroundColor Green
Disconnect-MgGraph | Out-Null
