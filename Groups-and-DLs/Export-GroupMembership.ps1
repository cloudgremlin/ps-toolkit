<#
.SYNOPSIS
    Export all Microsoft 365 / security groups with their members to CSV.
.DESCRIPTION
    Enumerates Graph groups and lists membership for audit or migration.
.PARAMETER OutputPath
    Directory for the report. Defaults to Downloads.
.NOTES
    Author  : Uzair Ahmad
    Requires: Microsoft.Graph.Groups
    Scopes  : Group.Read.All, GroupMember.Read.All
# TAG: content
.EXAMPLE
    .\Export-GroupMembership.ps1
#>
[CmdletBinding()]
param([string]$OutputPath = (Join-Path $env:USERPROFILE 'Downloads'))
$ErrorActionPreference = 'Stop'
Import-Module Microsoft.Graph.Groups -ErrorAction Stop
Connect-MgGraph -Scopes 'Group.Read.All','GroupMember.Read.All' -NoWelcome
if (-not (Test-Path $OutputPath)) { New-Item -ItemType Directory -Path $OutputPath -Force | Out-Null }
$report = New-Object System.Collections.Generic.List[object]
foreach ($g in Get-MgGroup -All) {
    $members = (Get-MgGroupMember -GroupId $g.Id -All).AdditionalProperties.userPrincipalName -join ';'
    $report.Add([pscustomobject]@{
        GroupName = $g.DisplayName; Mail = $g.Mail
        GroupType = ($g.GroupTypes -join ',') ; Members = $members
    })
}
$out = Join-Path $OutputPath "GroupMembership_$((Get-Date).ToString('yyyyMMdd_HHmm')).csv"
$report | Export-Csv $out -NoTypeInformation -Encoding UTF8
Write-Host "Saved $($report.Count) groups to $out" -ForegroundColor Green
Disconnect-MgGraph | Out-Null
