<#
.SYNOPSIS
    Bulk update user principal names (change domain) via Microsoft Graph.
.DESCRIPTION
    For each row in the CSV, updates the UPN from an old value to a new value.
    Accepts either explicit NewUPN values or an old/new domain swap.
.PARAMETER CsvPath
    CSV with 'UserPrincipalName' and optionally 'NewUPN' columns.
.PARAMETER OldDomain
    Old domain suffix to replace (used when NewUPN is not provided), e.g. 'old.onmicrosoft.com'.
.PARAMETER NewDomain
    New domain suffix, e.g. 'contoso.com'.
.PARAMETER OutputPath
    Directory for the change log. Defaults to Downloads.
.NOTES
    Author  : Uzair Ahmad
    Requires: Microsoft.Graph.Users
    Scopes  : User.ReadWrite.All
# TAG: content
.EXAMPLE
    .\Update-UserPrincipalName.ps1 -CsvPath .\users.csv -OldDomain 'old.onmicrosoft.com' -NewDomain 'contoso.com'
#>
[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory)][ValidateScript({ Test-Path $_ })][string]$CsvPath,
    [string]$OldDomain,
    [string]$NewDomain,
    [string]$OutputPath = (Join-Path $env:USERPROFILE 'Downloads')
)
$ErrorActionPreference = 'Stop'
Import-Module Microsoft.Graph.Users -ErrorAction Stop
Connect-MgGraph -Scopes 'User.ReadWrite.All' -NoWelcome
if (-not (Test-Path $OutputPath)) { New-Item -ItemType Directory -Path $OutputPath -Force | Out-Null }

$log = foreach ($user in Import-Csv $CsvPath) {
    $old = $user.UserPrincipalName
    $new = if ($user.PSObject.Properties.Name -contains 'NewUPN' -and $user.NewUPN) {
        $user.NewUPN
    } elseif ($OldDomain -and $NewDomain) {
        $old -replace [regex]::Escape("@$OldDomain"), "@$NewDomain"
    } else { $null }

    if (-not $new) {
        [pscustomobject]@{ OldUPN = $old; NewUPN = ''; Status = 'Skipped'; Error = 'No target UPN' }
        continue
    }
    try {
        $target = Get-MgUser -UserId $old -ErrorAction Stop
        if ($PSCmdlet.ShouldProcess($old, "Change UPN to $new")) {
            Update-MgUser -UserId $target.Id -UserPrincipalName $new -ErrorAction Stop
            Write-Host "Updated: $old -> $new" -ForegroundColor Green
            [pscustomobject]@{ OldUPN = $old; NewUPN = $new; Status = 'Success'; Error = '' }
        }
    } catch {
        [pscustomobject]@{ OldUPN = $old; NewUPN = $new; Status = 'Failed'; Error = $_.Exception.Message }
    }
}
$out = Join-Path $OutputPath "UPN_Change_Log_$((Get-Date).ToString('yyyyMMdd_HHmm')).csv"
$log | Export-Csv $out -NoTypeInformation -Encoding UTF8
Write-Host "Log: $out" -ForegroundColor Green
Disconnect-MgGraph | Out-Null
