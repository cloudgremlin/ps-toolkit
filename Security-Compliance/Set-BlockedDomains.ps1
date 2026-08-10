<#
.SYNOPSIS
    Add domains to the anti-spam blocked-senders (or allowed) list.
.DESCRIPTION
    Updates the Hosted Content Filter policy to block (default) or allow the domains
    supplied in a CSV or as a parameter array.
.PARAMETER Domains
    One or more domains to block/allow.
.PARAMETER CsvPath
    Optional CSV with a 'Domain' column (used instead of -Domains).
.PARAMETER Action
    'Block' (default) or 'Allow'.
.PARAMETER PolicyName
    Hosted content filter policy name. Default 'Default'.
.NOTES
    Author  : Uzair Ahmad
    Requires: ExchangeOnlineManagement
    Permission: Exchange Administrator / Security Administrator
# TAG: content
.EXAMPLE
    .\Set-BlockedDomains.ps1 -Domains 'malicious.example','spam.example'
#>
[CmdletBinding(SupportsShouldProcess)]
param(
    [string[]]$Domains,
    [ValidateScript({ -not $_ -or (Test-Path $_) })][string]$CsvPath,
    [ValidateSet('Block','Allow')][string]$Action = 'Block',
    [string]$PolicyName = 'Default'
)
$ErrorActionPreference = 'Stop'
Import-Module ExchangeOnlineManagement -ErrorAction Stop
Connect-ExchangeOnline -ShowBanner:$false
if ($CsvPath) { $Domains = (Import-Csv $CsvPath).Domain }
if (-not $Domains) { throw 'Provide -Domains or -CsvPath.' }
$param = if ($Action -eq 'Block') { @{ BlockedSenderDomains = @{ Add = $Domains } } }
         else { @{ AllowedSenderDomains = @{ Add = $Domains } } }
if ($PSCmdlet.ShouldProcess($PolicyName, "$Action $($Domains.Count) domains")) {
    Set-HostedContentFilterPolicy -Identity $PolicyName @param
    Write-Host "$Action applied to $($Domains.Count) domains on '$PolicyName'." -ForegroundColor Green
}
Disconnect-ExchangeOnline -Confirm:$false
