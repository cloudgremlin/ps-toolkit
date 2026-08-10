<#
.SYNOPSIS
    Stamp ExchangeGuid / ArchiveGuid onto on-prem or target mail users for migration.
.DESCRIPTION
    Reads a CSV of identities and their source ExchangeGuid (and optional ArchiveGuid)
    and applies them to the corresponding mail users. Used to match mailboxes during
    cross-tenant or hybrid moves.
.PARAMETER CsvPath
    CSV with 'Identity', 'ExchangeGuid', and optional 'ArchiveGuid' columns.
.NOTES
    Author  : Uzair Ahmad
    Requires: ExchangeOnlineManagement
    Permission: Exchange Administrator
# TAG: content
.EXAMPLE
    .\Update-ExchangeGuid.ps1 -CsvPath .\guidmap.csv
#>
[CmdletBinding(SupportsShouldProcess)]
param([Parameter(Mandatory)][ValidateScript({ Test-Path $_ })][string]$CsvPath)
$ErrorActionPreference = 'Stop'
Import-Module ExchangeOnlineManagement -ErrorAction Stop
Connect-ExchangeOnline -ShowBanner:$false
foreach ($row in Import-Csv $CsvPath) {
    try {
        if ($PSCmdlet.ShouldProcess($row.Identity, 'Set ExchangeGuid')) {
            Set-MailUser -Identity $row.Identity -ExchangeGuid $row.ExchangeGuid -ErrorAction Stop
            if ($row.ArchiveGuid) { Set-MailUser -Identity $row.Identity -ArchiveGuid $row.ArchiveGuid -ErrorAction SilentlyContinue }
            Write-Host "GUID set: $($row.Identity)" -ForegroundColor Green
        }
    } catch { Write-Warning "Failed for $($row.Identity): $($_.Exception.Message)" }
}
Disconnect-ExchangeOnline -Confirm:$false
