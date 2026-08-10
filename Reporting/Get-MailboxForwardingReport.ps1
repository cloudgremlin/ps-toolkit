<#
.SYNOPSIS
    Report all mailboxes that have forwarding configured.
.DESCRIPTION
    Lists mailboxes with ForwardingAddress or ForwardingSmtpAddress set and exports
    the details to CSV. Optionally filter to a single domain.
.PARAMETER Domain
    Optional domain to filter mailboxes (e.g. contoso.com).
.PARAMETER OutputPath
    Directory for the report. Defaults to Downloads.
.NOTES
    Author  : Uzair Ahmad
    Requires: ExchangeOnlineManagement
    Permission: Exchange Administrator / View-Only Recipients
# TAG: content
.EXAMPLE
    .\Get-MailboxForwardingReport.ps1 -Domain contoso.com
#>
[CmdletBinding()]
param(
    [string]$Domain,
    [string]$OutputPath = (Join-Path $env:USERPROFILE 'Downloads')
)
$ErrorActionPreference = 'Stop'
Import-Module ExchangeOnlineManagement -ErrorAction Stop
Connect-ExchangeOnline -ShowBanner:$false
if (-not (Test-Path $OutputPath)) { New-Item -ItemType Directory -Path $OutputPath -Force | Out-Null }

$mailboxes = if ($Domain) {
    Get-Mailbox -Filter "PrimarySmtpAddress -like '*@$Domain'" -ResultSize Unlimited
} else {
    Get-Mailbox -ResultSize Unlimited
}
$report = $mailboxes |
    Where-Object { $_.ForwardingAddress -or $_.ForwardingSmtpAddress } |
    Select-Object DisplayName, UserPrincipalName, ForwardingAddress, ForwardingSmtpAddress, DeliverToMailboxAndForward
$out = Join-Path $OutputPath "Forwarding_Report_$((Get-Date).ToString('yyyyMMdd_HHmm')).csv"
$report | Export-Csv -Path $out -NoTypeInformation -Encoding UTF8
Write-Host "Saved $($report.Count) rows to $out" -ForegroundColor Green
Disconnect-ExchangeOnline -Confirm:$false
