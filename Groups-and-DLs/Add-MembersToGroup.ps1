<#
.SYNOPSIS
    Add members to a Microsoft 365 group, security group, or distribution list.
.DESCRIPTION
    Adds members from a CSV to a target group. Supports Graph groups (M365/security)
    and Exchange distribution lists via -GroupType.
.PARAMETER GroupId
    Target group identity: object ID / mail nickname (Graph) or DL identity (Exchange).
.PARAMETER CsvPath
    CSV with a 'MemberUpn' column.
.PARAMETER GroupType
    'M365' (Graph) or 'DL' (Exchange). Default 'M365'.
.NOTES
    Author  : Uzair Ahmad
    Requires: Microsoft.Graph.Groups or ExchangeOnlineManagement
    Scopes  : GroupMember.ReadWrite.All (for M365)
# TAG: content
.EXAMPLE
    .\Add-MembersToGroup.ps1 -GroupId 'All-Staff' -CsvPath .\members.csv -GroupType DL
#>
[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory)][string]$GroupId,
    [Parameter(Mandatory)][ValidateScript({ Test-Path $_ })][string]$CsvPath,
    [ValidateSet('M365','DL')][string]$GroupType = 'M365'
)
$ErrorActionPreference = 'Stop'
$members = Import-Csv $CsvPath
if ($GroupType -eq 'DL') {
    Import-Module ExchangeOnlineManagement -ErrorAction Stop
    Connect-ExchangeOnline -ShowBanner:$false
    foreach ($m in $members) {
        try { Add-DistributionGroupMember -Identity $GroupId -Member $m.MemberUpn -ErrorAction Stop
              Write-Host "Added: $($m.MemberUpn)" -ForegroundColor Green }
        catch { Write-Warning "Failed for $($m.MemberUpn): $($_.Exception.Message)" }
    }
    Disconnect-ExchangeOnline -Confirm:$false
} else {
    Import-Module Microsoft.Graph.Groups -ErrorAction Stop
    Connect-MgGraph -Scopes 'GroupMember.ReadWrite.All' -NoWelcome
    $grp = Get-MgGroup -Filter "mailNickname eq '$GroupId' or id eq '$GroupId'" | Select-Object -First 1
    foreach ($m in $members) {
        try {
            $u = Get-MgUser -UserId $m.MemberUpn
            New-MgGroupMember -GroupId $grp.Id -DirectoryObjectId $u.Id
            Write-Host "Added: $($m.MemberUpn)" -ForegroundColor Green
        } catch { Write-Warning "Failed for $($m.MemberUpn): $($_.Exception.Message)" }
    }
    Disconnect-MgGraph | Out-Null
}
