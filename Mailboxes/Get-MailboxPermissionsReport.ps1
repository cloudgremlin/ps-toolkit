<#
.SYNOPSIS
    Export FullAccess, SendAs, and SendOnBehalf permissions for all mailboxes.
.DESCRIPTION
    Produces a delegation report across shared (or all) mailboxes for audits and
    tenant migrations.
.PARAMETER Scope
    'Shared' (default) or 'All'.
.PARAMETER OutputPath
    Directory for the report. Defaults to Downloads.
.NOTES
    Author  : Uzair Ahmad
    Requires: ExchangeOnlineManagement
    Permission: Exchange Administrator / View-Only Recipients
# TAG: content
.EXAMPLE
    .\Get-MailboxPermissionsReport.ps1 -Scope All
#>
[CmdletBinding()]
param(
    [ValidateSet('Shared','All')][string]$Scope = 'Shared',
    [string]$OutputPath = (Join-Path $env:USERPROFILE 'Downloads')
)
$ErrorActionPreference = 'Stop'
Import-Module ExchangeOnlineManagement -ErrorAction Stop
Connect-ExchangeOnline -ShowBanner:$false
if (-not (Test-Path $OutputPath)) { New-Item -ItemType Directory -Path $OutputPath -Force | Out-Null }
$mbx = if ($Scope -eq 'Shared') { Get-Mailbox -RecipientTypeDetails SharedMailbox -ResultSize Unlimited }
       else { Get-Mailbox -ResultSize Unlimited }
$report = New-Object System.Collections.Generic.List[object]
foreach ($m in $mbx) {
    $sob = ((Get-Mailbox $m.Identity).GrantSendOnBehalfTo) -join ';'
    Get-MailboxPermission -Identity $m.Identity |
        Where-Object { $_.AccessRights -match 'FullAccess' -and -not $_.IsInherited -and $_.User -notmatch 'NT AUTHORITY' } |
        ForEach-Object { $report.Add([pscustomobject]@{ Mailbox=$m.PrimarySmtpAddress; Trustee=$_.User; Right='FullAccess'; SendOnBehalf=$sob }) }
    Get-RecipientPermission -Identity $m.Identity |
        Where-Object { $_.AccessRights -match 'SendAs' -and $_.Trustee -notmatch 'NT AUTHORITY' } |
        ForEach-Object { $report.Add([pscustomobject]@{ Mailbox=$m.PrimarySmtpAddress; Trustee=$_.Trustee; Right='SendAs'; SendOnBehalf=$sob }) }
}
$out = Join-Path $OutputPath "MailboxPermissions_$((Get-Date).ToString('yyyyMMdd_HHmm')).csv"
$report | Export-Csv $out -NoTypeInformation -Encoding UTF8
Write-Host "Saved $($report.Count) rows to $out" -ForegroundColor Green
Disconnect-ExchangeOnline -Confirm:$false
