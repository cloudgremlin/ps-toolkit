<#
.SYNOPSIS
    Enable litigation hold on all user mailboxes for a given duration.
.DESCRIPTION
    Applies litigation hold to every UserMailbox with a configurable duration (days).
.PARAMETER DurationDays
    Hold duration in days. Default 2555 (~7 years).
.NOTES
    Author  : Uzair Ahmad
    Requires: ExchangeOnlineManagement
    Permission: Exchange Administrator (Litigation Hold role)
# TAG: content
.EXAMPLE
    .\Set-LitigationHold.ps1 -DurationDays 2555
#>
[CmdletBinding(SupportsShouldProcess)]
param(
    [int]$DurationDays = 2555
)
$ErrorActionPreference = 'Stop'
Import-Module ExchangeOnlineManagement -ErrorAction Stop
Connect-ExchangeOnline -ShowBanner:$false
Get-Mailbox -ResultSize Unlimited -Filter "RecipientTypeDetails -eq 'UserMailbox'" | ForEach-Object {
    if ($PSCmdlet.ShouldProcess($_.PrimarySmtpAddress, 'Enable litigation hold')) {
        Set-Mailbox -Identity $_.Identity -LitigationHoldEnabled $true -LitigationHoldDuration $DurationDays
        Write-Host "Hold enabled: $($_.PrimarySmtpAddress)" -ForegroundColor Green
    }
}
Disconnect-ExchangeOnline -Confirm:$false
