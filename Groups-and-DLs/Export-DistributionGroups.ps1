<#
.SYNOPSIS
    Export distribution groups and their members to CSV (migration-ready).
.DESCRIPTION
    Exports each distribution group with managers/owners and members, suitable for
    re-import into a target tenant. Use with Import-DistributionGroups.ps1.
.PARAMETER OutputPath
    Directory for the export files. Defaults to Downloads.
.NOTES
    Author  : Uzair Ahmad
    Requires: ExchangeOnlineManagement
    Permission: Exchange Administrator / Recipient Management
# TAG: content
.EXAMPLE
    .\Export-DistributionGroups.ps1 -OutputPath 'D:\Migration'
#>
[CmdletBinding()]
param(
    [string]$OutputPath = (Join-Path $env:USERPROFILE 'Downloads')
)
$ErrorActionPreference = 'Stop'
Import-Module ExchangeOnlineManagement -ErrorAction Stop
Connect-ExchangeOnline -ShowBanner:$false
if (-not (Test-Path $OutputPath)) { New-Item -ItemType Directory -Path $OutputPath -Force | Out-Null }

$results = foreach ($group in Get-DistributionGroup -ResultSize Unlimited) {
    $managers = (Get-DistributionGroup -Identity $group.Identity).ManagedBy -join ';'
    $members  = (Get-DistributionGroupMember -Identity $group.Identity | Select-Object -ExpandProperty PrimarySmtpAddress) -join ';'
    [pscustomobject]@{
        DisplayName        = $group.DisplayName
        Alias              = $group.Alias
        PrimarySmtpAddress = $group.PrimarySmtpAddress
        Managers           = $managers
        Members            = $members
    }
}
$out = Join-Path $OutputPath "DistributionGroups_$((Get-Date).ToString('yyyyMMdd_HHmm')).csv"
$results | Export-Csv -Path $out -NoTypeInformation -Encoding UTF8
Write-Host "Exported $($results.Count) groups to $out" -ForegroundColor Green
Disconnect-ExchangeOnline -Confirm:$false
