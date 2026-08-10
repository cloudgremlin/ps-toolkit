<#
.SYNOPSIS
    Export all Microsoft Teams with owners, members, channel counts to CSV.
.DESCRIPTION
    Enumerates every Team in the tenant and reports name, visibility, mail nickname,
    channel count, member count, owner count, owners and members.
.PARAMETER OutputPath
    Directory for the report. Defaults to Downloads.
.NOTES
    Author  : Uzair Ahmad
    Requires: MicrosoftTeams
    Permission: Teams Administrator / Global Reader
# TAG: content
.EXAMPLE
    .\Get-TeamsReport.ps1 -OutputPath 'D:\Reports'
#>
[CmdletBinding()]
param(
    [string]$OutputPath = (Join-Path $env:USERPROFILE 'Downloads')
)
$ErrorActionPreference = 'Stop'
Import-Module MicrosoftTeams -ErrorAction Stop
Connect-MicrosoftTeams | Out-Null
if (-not (Test-Path $OutputPath)) { New-Item -ItemType Directory -Path $OutputPath -Force | Out-Null }

$report = New-Object System.Collections.Generic.List[object]
$count = 0
Get-Team | ForEach-Object {
    $count++
    Write-Progress -Activity 'Processing Teams' -Status "$count : $($_.DisplayName)"
    $users = Get-TeamUser -GroupId $_.GroupId
    $report.Add([pscustomobject]@{
        TeamName     = $_.DisplayName
        Visibility   = $_.Visibility
        MailNickName = $_.MailNickName
        Description  = $_.Description
        Archived     = $_.Archived
        ChannelCount = (Get-TeamChannel -GroupId $_.GroupId).Count
        MemberCount  = ($users | Where-Object Role -eq 'Member').Count
        OwnerCount   = ($users | Where-Object Role -eq 'Owner').Count
        Owners       = (($users | Where-Object Role -eq 'Owner').User) -join '; '
    })
}
$out = Join-Path $OutputPath "Teams_Report_$((Get-Date).ToString('yyyyMMdd_HHmm')).csv"
$report | Export-Csv -Path $out -NoTypeInformation -Encoding UTF8
Write-Host "Saved $($report.Count) teams to $out" -ForegroundColor Green
Disconnect-MicrosoftTeams | Out-Null
