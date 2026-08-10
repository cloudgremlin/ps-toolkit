<#
.SYNOPSIS
    Change the primary SMTP address of distribution groups in bulk.
.DESCRIPTION
    Reads a CSV of group + new primary email and updates each DL, verifying the change.
.PARAMETER CsvPath
    CSV with 'GroupName' and 'NewPrimaryEmail' columns.
.NOTES
    Author  : Uzair Ahmad
    Requires: ExchangeOnlineManagement
    Permission: Exchange Administrator
# TAG: content
.EXAMPLE
    .\Set-DLPrimarySmtp.ps1 -CsvPath .\dlsmtp.csv
#>
[CmdletBinding(SupportsShouldProcess)]
param([Parameter(Mandatory)][ValidateScript({ Test-Path $_ })][string]$CsvPath)
$ErrorActionPreference = 'Stop'
Import-Module ExchangeOnlineManagement -ErrorAction Stop
Connect-ExchangeOnline -ShowBanner:$false
foreach ($row in Import-Csv $CsvPath) {
    try {
        if ($PSCmdlet.ShouldProcess($row.GroupName, "Set SMTP $($row.NewPrimaryEmail)")) {
            Set-DistributionGroup -Identity $row.GroupName -EmailAddresses @{ add = "SMTP:$($row.NewPrimaryEmail)" }
            $dg = Get-DistributionGroup -Identity $row.GroupName
            Write-Host "Updated $($row.GroupName) -> $($dg.PrimarySmtpAddress)" -ForegroundColor Green
        }
    } catch { Write-Warning "Failed for $($row.GroupName): $($_.Exception.Message)" }
}
Disconnect-ExchangeOnline -Confirm:$false
