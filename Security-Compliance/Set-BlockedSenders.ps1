<#
.SYNOPSIS
    Add individual sender addresses to the blocked (or allowed) list.
.DESCRIPTION
    Updates the Hosted Content Filter policy's blocked/allowed sender addresses.
.PARAMETER Senders
    One or more sender email addresses.
.PARAMETER CsvPath
    Optional CSV with a 'Sender' column.
.PARAMETER Action
    'Block' (default) or 'Allow'.
.PARAMETER PolicyName
    Policy name. Default 'Default'.
.NOTES
    Author  : Uzair Ahmad
    Requires: ExchangeOnlineManagement
    Permission: Exchange Administrator / Security Administrator
# TAG: content
.EXAMPLE
    .\Set-BlockedSenders.ps1 -Senders 'bad@example.com'
#>
[CmdletBinding(SupportsShouldProcess)]
param(
    [string[]]$Senders,
    [ValidateScript({ -not $_ -or (Test-Path $_) })][string]$CsvPath,
    [ValidateSet('Block','Allow')][string]$Action = 'Block',
    [string]$PolicyName = 'Default'
)
$ErrorActionPreference = 'Stop'
Import-Module ExchangeOnlineManagement -ErrorAction Stop
Connect-ExchangeOnline -ShowBanner:$false
if ($CsvPath) { $Senders = (Import-Csv $CsvPath).Sender }
if (-not $Senders) { throw 'Provide -Senders or -CsvPath.' }
$param = if ($Action -eq 'Block') { @{ BlockedSenders = @{ Add = $Senders } } }
         else { @{ AllowedSenders = @{ Add = $Senders } } }
if ($PSCmdlet.ShouldProcess($PolicyName, "$Action $($Senders.Count) senders")) {
    Set-HostedContentFilterPolicy -Identity $PolicyName @param
    Write-Host "$Action applied to $($Senders.Count) senders." -ForegroundColor Green
}
Disconnect-ExchangeOnline -Confirm:$false
