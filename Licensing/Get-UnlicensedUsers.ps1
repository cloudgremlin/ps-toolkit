<#
.SYNOPSIS
    Export all enabled users who have no license assigned.
.DESCRIPTION
    Finds enabled member accounts with no assigned licenses via Graph and exports them.
.PARAMETER OutputPath
    Directory for the report. Defaults to Downloads.
.NOTES
    Author  : Uzair Ahmad
    Requires: Microsoft.Graph.Users
    Scopes  : User.Read.All
# TAG: content
.EXAMPLE
    .\Get-UnlicensedUsers.ps1
#>
[CmdletBinding()]
param([string]$OutputPath = (Join-Path $env:USERPROFILE 'Downloads'))
$ErrorActionPreference = 'Stop'
Import-Module Microsoft.Graph.Users -ErrorAction Stop
Connect-MgGraph -Scopes 'User.Read.All' -NoWelcome
if (-not (Test-Path $OutputPath)) { New-Item -ItemType Directory -Path $OutputPath -Force | Out-Null }
$report = Get-MgUser -All -Property UserPrincipalName,DisplayName,AccountEnabled,AssignedLicenses,UserType |
    Where-Object { $_.AccountEnabled -and $_.UserType -eq 'Member' -and $_.AssignedLicenses.Count -eq 0 } |
    Select-Object DisplayName, UserPrincipalName
$out = Join-Path $OutputPath "Unlicensed_Users_$((Get-Date).ToString('yyyyMMdd_HHmm')).csv"
$report | Export-Csv $out -NoTypeInformation -Encoding UTF8
Write-Host "Saved $($report.Count) unlicensed users to $out" -ForegroundColor Green
Disconnect-MgGraph | Out-Null
