<#
.SYNOPSIS
    Enable online archive and auto-expanding archive for mailboxes in bulk.
.DESCRIPTION
    Enables the archive mailbox for each UPN in a CSV (or all user mailboxes) and
    optionally enables auto-expanding archive.
.PARAMETER CsvPath
    Optional CSV with 'UserPrincipalName'. If omitted, applies to all user mailboxes.
.PARAMETER AutoExpanding
    Also enable auto-expanding archive.
.NOTES
    Author  : Uzair Ahmad
    Requires: ExchangeOnlineManagement
    Permission: Exchange Administrator
# TAG: content
.EXAMPLE
    .\Enable-MailboxArchive.ps1 -AutoExpanding
#>
[CmdletBinding(SupportsShouldProcess)]
param(
    [ValidateScript({ -not $_ -or (Test-Path $_) })][string]$CsvPath,
    [switch]$AutoExpanding
)
$ErrorActionPreference = 'Stop'
Import-Module ExchangeOnlineManagement -ErrorAction Stop
Connect-ExchangeOnline -ShowBanner:$false
$targets = if ($CsvPath) { Import-Csv $CsvPath | ForEach-Object { $_.UserPrincipalName } }
           else { (Get-Mailbox -ResultSize Unlimited -Filter "ArchiveStatus -eq 'None' -and RecipientTypeDetails -eq 'UserMailbox'").PrimarySmtpAddress }
foreach ($id in $targets) {
    try {
        if ($PSCmdlet.ShouldProcess($id, 'Enable archive')) {
            Enable-Mailbox -Identity $id -Archive -ErrorAction Stop | Out-Null
            if ($AutoExpanding) { Enable-Mailbox -Identity $id -AutoExpandingArchive -ErrorAction SilentlyContinue | Out-Null }
            Write-Host "Archive enabled: $id" -ForegroundColor Green
        }
    } catch { Write-Warning "Failed for ${id}: $($_.Exception.Message)" }
}
Disconnect-ExchangeOnline -Confirm:$false
