<#
.SYNOPSIS
    Enable mailbox auditing tenant-wide and per mailbox with a full action set.
.DESCRIPTION
    Turns on org-level audit (if disabled) and enables auditing on each mailbox with
    owner/delegate/admin actions.
.NOTES
    Author  : Uzair Ahmad
    Requires: ExchangeOnlineManagement
    Permission: Exchange Administrator
# TAG: content
.EXAMPLE
    .\Enable-MailboxAuditing.ps1
#>
[CmdletBinding(SupportsShouldProcess)]
param()
$ErrorActionPreference = 'Stop'
Import-Module ExchangeOnlineManagement -ErrorAction Stop
Connect-ExchangeOnline -ShowBanner:$false
if ((Get-OrganizationConfig).AuditDisabled) {
    if ($PSCmdlet.ShouldProcess('Organization', 'Enable audit')) {
        Set-OrganizationConfig -AuditDisabled $false
    }
}
Get-Mailbox -ResultSize Unlimited | ForEach-Object {
    if ($PSCmdlet.ShouldProcess($_.PrimarySmtpAddress, 'Enable audit')) {
        Set-Mailbox -Identity $_.Identity -AuditEnabled $true -AuditLogAgeLimit 180
        Write-Host "Audit enabled: $($_.PrimarySmtpAddress)" -ForegroundColor Green
    }
}
Disconnect-ExchangeOnline -Confirm:$false
