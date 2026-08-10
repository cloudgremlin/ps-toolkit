<#
.SYNOPSIS
    Export per-user license (SKU) details to CSV.
.DESCRIPTION
    For each user in a CSV (or all users), reports assigned license SKUs via Graph.
.PARAMETER CsvPath
    Optional CSV with a 'UserPrincipalName' column; if omitted, all users are reported.
.PARAMETER OutputPath
    Directory for the report. Defaults to Downloads.
.NOTES
    Author  : Uzair Ahmad
    Requires: Microsoft.Graph.Users
    Scopes  : User.Read.All, Organization.Read.All
# TAG: content
.EXAMPLE
    .\Get-LicenseReport.ps1 -OutputPath 'D:\Reports'
#>
[CmdletBinding()]
param(
    [ValidateScript({ -not $_ -or (Test-Path $_) })][string]$CsvPath,
    [string]$OutputPath = (Join-Path $env:USERPROFILE 'Downloads')
)
$ErrorActionPreference = 'Stop'
Import-Module Microsoft.Graph.Users -ErrorAction Stop
Connect-MgGraph -Scopes 'User.Read.All','Organization.Read.All' -NoWelcome
if (-not (Test-Path $OutputPath)) { New-Item -ItemType Directory -Path $OutputPath -Force | Out-Null }

$users = if ($CsvPath) { Import-Csv $CsvPath | ForEach-Object { $_.UserPrincipalName } }
         else { (Get-MgUser -All -Property UserPrincipalName).UserPrincipalName }

$report = foreach ($upn in $users) {
    try {
        foreach ($lic in Get-MgUserLicenseDetail -UserId $upn) {
            [pscustomobject]@{ UserPrincipalName = $upn; SkuPartNumber = $lic.SkuPartNumber }
        }
    } catch { Write-Warning "Failed for ${upn}: $($_.Exception.Message)" }
}
$out = Join-Path $OutputPath "License_Report_$((Get-Date).ToString('yyyyMMdd_HHmm')).csv"
$report | Export-Csv -Path $out -NoTypeInformation -Encoding UTF8
Write-Host "Saved: $out" -ForegroundColor Green
Disconnect-MgGraph | Out-Null
