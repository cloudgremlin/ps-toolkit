<#
.SYNOPSIS
    Grant FullAccess and/or SendAs delegation on mailboxes in bulk.
.DESCRIPTION
    Reads a CSV and applies mailbox permissions (FullAccess, SendAs) for a delegate.
.PARAMETER CsvPath
    CSV with 'Mailbox', 'Delegate', and 'AccessRights' (FullAccess|SendAs|Both) columns.
.NOTES
    Author  : Uzair Ahmad
    Requires: ExchangeOnlineManagement
    Permission: Exchange Administrator
# TAG: content
.EXAMPLE
    .\Set-MailboxDelegation.ps1 -CsvPath .\delegation.csv
#>
[CmdletBinding(SupportsShouldProcess)]
param([Parameter(Mandatory)][ValidateScript({ Test-Path $_ })][string]$CsvPath)
$ErrorActionPreference = 'Stop'
Import-Module ExchangeOnlineManagement -ErrorAction Stop
Connect-ExchangeOnline -ShowBanner:$false
foreach ($row in Import-Csv $CsvPath) {
    try {
        if ($PSCmdlet.ShouldProcess($row.Mailbox, "Delegate to $($row.Delegate)")) {
            if ($row.AccessRights -in 'FullAccess','Both') {
                Add-MailboxPermission -Identity $row.Mailbox -User $row.Delegate -AccessRights FullAccess -AutoMapping $true -ErrorAction Stop | Out-Null
            }
            if ($row.AccessRights -in 'SendAs','Both') {
                Add-RecipientPermission -Identity $row.Mailbox -Trustee $row.Delegate -AccessRights SendAs -Confirm:$false -ErrorAction Stop | Out-Null
            }
            Write-Host "Delegated: $($row.Mailbox) -> $($row.Delegate)" -ForegroundColor Green
        }
    } catch { Write-Warning "Failed for $($row.Mailbox): $($_.Exception.Message)" }
}
Disconnect-ExchangeOnline -Confirm:$false
