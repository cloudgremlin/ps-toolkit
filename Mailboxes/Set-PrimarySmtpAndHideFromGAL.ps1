<#
.SYNOPSIS
    Set a new primary SMTP address and/or hide recipients from the GAL in bulk.
.DESCRIPTION
    For each row, optionally promotes a new primary SMTP address and optionally hides
    the recipient from the Global Address List.
.PARAMETER CsvPath
    CSV with 'Identity', optional 'NewPrimarySmtp', and optional 'HideFromGAL' (true/false).
.NOTES
    Author  : Uzair Ahmad
    Requires: ExchangeOnlineManagement
    Permission: Exchange Administrator
# TAG: content
.EXAMPLE
    .\Set-PrimarySmtpAndHideFromGAL.ps1 -CsvPath .\smtp.csv
#>
[CmdletBinding(SupportsShouldProcess)]
param([Parameter(Mandatory)][ValidateScript({ Test-Path $_ })][string]$CsvPath)
$ErrorActionPreference = 'Stop'
Import-Module ExchangeOnlineManagement -ErrorAction Stop
Connect-ExchangeOnline -ShowBanner:$false
foreach ($row in Import-Csv $CsvPath) {
    try {
        if ($row.NewPrimarySmtp) {
            Set-Mailbox -Identity $row.Identity -MicrosoftOnlineServicesID $row.NewPrimarySmtp -ErrorAction SilentlyContinue
            Set-Mailbox -Identity $row.Identity -EmailAddresses @{ add = "SMTP:$($row.NewPrimarySmtp)" }
        }
        if ($row.HideFromGAL -eq 'true') {
            Set-Mailbox -Identity $row.Identity -HiddenFromAddressListsEnabled $true
        }
        Write-Host "Updated: $($row.Identity)" -ForegroundColor Green
    } catch { Write-Warning "Failed for $($row.Identity): $($_.Exception.Message)" }
}
Disconnect-ExchangeOnline -Confirm:$false
