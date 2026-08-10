<#
.SYNOPSIS
    Create shared mailboxes and assign delegates in bulk.
.DESCRIPTION
    For each row, creates a shared mailbox and grants FullAccess + SendAs to the
    listed delegates (semicolon-separated).
.PARAMETER CsvPath
    CSV with 'Name', 'PrimarySmtpAddress', 'Delegates' columns.
.NOTES
    Author  : Uzair Ahmad
    Requires: ExchangeOnlineManagement
    Permission: Exchange Administrator
# TAG: content
.EXAMPLE
    .\New-SharedMailbox.ps1 -CsvPath .\shared.csv
#>
[CmdletBinding(SupportsShouldProcess)]
param([Parameter(Mandatory)][ValidateScript({ Test-Path $_ })][string]$CsvPath)
$ErrorActionPreference = 'Stop'
Import-Module ExchangeOnlineManagement -ErrorAction Stop
Connect-ExchangeOnline -ShowBanner:$false
foreach ($row in Import-Csv $CsvPath) {
    try {
        if ($PSCmdlet.ShouldProcess($row.PrimarySmtpAddress, 'Create shared mailbox')) {
            New-Mailbox -Shared -Name $row.Name -PrimarySmtpAddress $row.PrimarySmtpAddress -ErrorAction Stop | Out-Null
            foreach ($d in ($row.Delegates -split ';' | Where-Object { $_ })) {
                Add-MailboxPermission -Identity $row.PrimarySmtpAddress -User $d.Trim() -AccessRights FullAccess -AutoMapping $true | Out-Null
                Add-RecipientPermission -Identity $row.PrimarySmtpAddress -Trustee $d.Trim() -AccessRights SendAs -Confirm:$false | Out-Null
            }
            Write-Host "Created shared: $($row.PrimarySmtpAddress)" -ForegroundColor Green
        }
    } catch { Write-Warning "Failed for $($row.PrimarySmtpAddress): $($_.Exception.Message)" }
}
Disconnect-ExchangeOnline -Confirm:$false
