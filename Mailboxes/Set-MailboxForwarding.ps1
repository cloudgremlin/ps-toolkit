<#
.SYNOPSIS
    Configure mailbox forwarding in bulk from a CSV.
.DESCRIPTION
    Sets ForwardingSmtpAddress (and optionally keeps a copy) for each mailbox listed.
.PARAMETER CsvPath
    CSV with 'Mailbox' and 'ForwardTo' columns; optional 'KeepCopy' (true/false).
.NOTES
    Author  : Uzair Ahmad
    Requires: ExchangeOnlineManagement
    Permission: Exchange Administrator
# TAG: content
.EXAMPLE
    .\Set-MailboxForwarding.ps1 -CsvPath .\forwarding.csv
#>
[CmdletBinding(SupportsShouldProcess)]
param([Parameter(Mandatory)][ValidateScript({ Test-Path $_ })][string]$CsvPath)
$ErrorActionPreference = 'Stop'
Import-Module ExchangeOnlineManagement -ErrorAction Stop
Connect-ExchangeOnline -ShowBanner:$false
foreach ($row in Import-Csv $CsvPath) {
    $keep = ($row.KeepCopy -eq 'true')
    try {
        if ($PSCmdlet.ShouldProcess($row.Mailbox, "Forward to $($row.ForwardTo)")) {
            Set-Mailbox -Identity $row.Mailbox -ForwardingSmtpAddress $row.ForwardTo -DeliverToMailboxAndForward $keep
            Write-Host "Forwarding set: $($row.Mailbox)" -ForegroundColor Green
        }
    } catch { Write-Warning "Failed for $($row.Mailbox): $($_.Exception.Message)" }
}
Disconnect-ExchangeOnline -Confirm:$false
