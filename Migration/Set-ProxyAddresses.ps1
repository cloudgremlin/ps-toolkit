<#
.SYNOPSIS
    Bulk-add proxy addresses and set target routing for tenant migrations.
.DESCRIPTION
    For each row, adds one or more secondary SMTP proxy addresses (semicolon-separated)
    and optionally sets a target-delivery (mail.onmicrosoft.com) routing address.
.PARAMETER CsvPath
    CSV with 'Identity', 'ProxyAddresses', optional 'TargetAddress'.
.NOTES
    Author  : Uzair Ahmad
    Requires: ExchangeOnlineManagement
    Permission: Exchange Administrator
# TAG: content
.EXAMPLE
    .\Set-ProxyAddresses.ps1 -CsvPath .\proxy.csv
#>
[CmdletBinding(SupportsShouldProcess)]
param([Parameter(Mandatory)][ValidateScript({ Test-Path $_ })][string]$CsvPath)
$ErrorActionPreference = 'Stop'
Import-Module ExchangeOnlineManagement -ErrorAction Stop
Connect-ExchangeOnline -ShowBanner:$false
foreach ($row in Import-Csv $CsvPath) {
    try {
        foreach ($p in ($row.ProxyAddresses -split ';' | Where-Object { $_ })) {
            Set-Mailbox -Identity $row.Identity -EmailAddresses @{ add = "smtp:$($p.Trim())" } -ErrorAction SilentlyContinue
        }
        if ($row.TargetAddress) { Set-MailUser -Identity $row.Identity -ExternalEmailAddress $row.TargetAddress -ErrorAction SilentlyContinue }
        Write-Host "Proxies set: $($row.Identity)" -ForegroundColor Green
    } catch { Write-Warning "Failed for $($row.Identity): $($_.Exception.Message)" }
}
Disconnect-ExchangeOnline -Confirm:$false
