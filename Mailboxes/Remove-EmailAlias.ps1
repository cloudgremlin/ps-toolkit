<#
.SYNOPSIS
    Remove one or more secondary SMTP aliases from mailboxes in bulk.
.DESCRIPTION
    For each row, removes the specified proxy address (alias) from the mailbox while
    preserving the primary SMTP address.
.PARAMETER CsvPath
    CSV with 'Mailbox' and 'AliasToRemove' columns.
.NOTES
    Author  : Uzair Ahmad
    Requires: ExchangeOnlineManagement
    Permission: Exchange Administrator
# TAG: content
.EXAMPLE
    .\Remove-EmailAlias.ps1 -CsvPath .\aliases.csv
#>
[CmdletBinding(SupportsShouldProcess)]
param([Parameter(Mandatory)][ValidateScript({ Test-Path $_ })][string]$CsvPath)
$ErrorActionPreference = 'Stop'
Import-Module ExchangeOnlineManagement -ErrorAction Stop
Connect-ExchangeOnline -ShowBanner:$false
foreach ($row in Import-Csv $CsvPath) {
    try {
        if ($PSCmdlet.ShouldProcess($row.Mailbox, "Remove alias $($row.AliasToRemove)")) {
            Set-Mailbox -Identity $row.Mailbox -EmailAddresses @{ remove = $row.AliasToRemove }
            Write-Host "Removed $($row.AliasToRemove) from $($row.Mailbox)" -ForegroundColor Green
        }
    } catch { Write-Warning "Failed for $($row.Mailbox): $($_.Exception.Message)" }
}
Disconnect-ExchangeOnline -Confirm:$false
