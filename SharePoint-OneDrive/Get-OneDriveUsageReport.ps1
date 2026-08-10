<#
.SYNOPSIS
    Export OneDrive for Business site usage (owner, quota, storage used) to CSV.
.DESCRIPTION
    Connects to SharePoint Online admin and lists all personal (OneDrive) sites with
    storage quota, current usage, and last modified date.
.PARAMETER AdminUrl
    SharePoint Online admin center URL, e.g. https://contoso-admin.sharepoint.com
.PARAMETER OutputPath
    Directory for the report. Defaults to Downloads.
.NOTES
    Author  : Uzair Ahmad
    Requires: Microsoft.Online.SharePoint.PowerShell
    Permission: SharePoint Administrator
# TAG: content
.EXAMPLE
    .\Get-OneDriveUsageReport.ps1 -AdminUrl 'https://contoso-admin.sharepoint.com'
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$AdminUrl,
    [string]$OutputPath = (Join-Path $env:USERPROFILE 'Downloads')
)
$ErrorActionPreference = 'Stop'
Import-Module Microsoft.Online.SharePoint.PowerShell -ErrorAction Stop
Connect-SPOService -Url $AdminUrl
if (-not (Test-Path $OutputPath)) { New-Item -ItemType Directory -Path $OutputPath -Force | Out-Null }

$out = Join-Path $OutputPath "OneDrive_Usage_$((Get-Date).ToString('yyyyMMdd_HHmm')).csv"
Get-SPOSite -IncludePersonalSite $true -Limit All -Filter "Url -like '-my.sharepoint.com/personal/'" |
    Select-Object Url, Owner, StorageQuota, StorageUsageCurrent, LastContentModifiedDate |
    Export-Csv -Path $out -NoTypeInformation -Encoding UTF8
Write-Host "Saved: $out" -ForegroundColor Green
