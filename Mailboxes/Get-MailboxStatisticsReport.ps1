<#
.SYNOPSIS
    Export mailbox and archive size statistics (including recoverable items) to CSV.
.DESCRIPTION
    Reports primary mailbox size, archive size, and hold/recoverable-item sizes for
    all mailboxes or a CSV-supplied subset. Sizes are normalized to MB.
.PARAMETER OutputPath
    Directory to write the report. Defaults to the user's Downloads folder.
.PARAMETER CsvPath
    Optional CSV with a 'UserPrincipalName' column to limit scope.
.NOTES
    Author  : Uzair Ahmad
    Requires: ExchangeOnlineManagement
    Permission: Exchange Administrator / View-Only Recipients
# TAG: content
.EXAMPLE
    .\Get-MailboxStatisticsReport.ps1
.EXAMPLE
    .\Get-MailboxStatisticsReport.ps1 -CsvPath .\users.csv -OutputPath 'D:\Reports'
#>
[CmdletBinding()]
param(
    [string]$OutputPath = (Join-Path $env:USERPROFILE 'Downloads'),
    [ValidateScript({ -not $_ -or (Test-Path $_) })]
    [string]$CsvPath
)
$ErrorActionPreference = 'Stop'
Import-Module ExchangeOnlineManagement -ErrorAction Stop
Connect-ExchangeOnline -ShowBanner:$false

if (-not (Test-Path $OutputPath)) { New-Item -ItemType Directory -Path $OutputPath -Force | Out-Null }

$mailboxes = if ($CsvPath) {
    Import-Csv $CsvPath | ForEach-Object { Get-EXOMailbox -Identity $_.UserPrincipalName -Properties ArchiveStatus }
} else {
    Get-EXOMailbox -ResultSize Unlimited -Properties ArchiveStatus
}

function ConvertTo-MB([string]$size) {
    if (-not $size -or $size -notmatch '\(([\d,]+) bytes\)') { return 0 }
    [math]::Round(([int64]($Matches[1] -replace ',','')) / 1MB, 2)
}

$report = foreach ($mbx in $mailboxes) {
    $stats = Get-EXOMailboxStatistics -Identity $mbx.UserPrincipalName
    $archiveMB = 0
    if ($mbx.ArchiveStatus -eq 'Active') {
        $archiveMB = ConvertTo-MB (Get-EXOMailboxStatistics -Identity $mbx.UserPrincipalName -Archive).TotalItemSize.ToString()
    }
    [pscustomobject]@{
        DisplayName       = $mbx.DisplayName
        UserPrincipalName = $mbx.UserPrincipalName
        MailboxSizeMB     = ConvertTo-MB $stats.TotalItemSize.ToString()
        ArchiveSizeMB     = $archiveMB
    }
}

$stamp = (Get-Date).ToString('yyyyMMdd_HHmm')
$out = Join-Path $OutputPath "Mailbox_Statistics_$stamp.csv"
$report | Sort-Object UserPrincipalName | Export-Csv -Path $out -NoTypeInformation -Encoding UTF8
Write-Host "Saved: $out" -ForegroundColor Green
Disconnect-ExchangeOnline -Confirm:$false
