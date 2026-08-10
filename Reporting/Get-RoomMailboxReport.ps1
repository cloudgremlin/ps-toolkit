<#
.SYNOPSIS
    Export room and equipment mailboxes with capacity and booking settings.
.DESCRIPTION
    Lists all room/equipment mailboxes and their key calendar processing settings.
.PARAMETER OutputPath
    Directory for the report. Defaults to Downloads.
.NOTES
    Author  : Uzair Ahmad
    Requires: ExchangeOnlineManagement
    Permission: Exchange Administrator / View-Only Recipients
# TAG: content
.EXAMPLE
    .\Get-RoomMailboxReport.ps1
#>
[CmdletBinding()]
param([string]$OutputPath = (Join-Path $env:USERPROFILE 'Downloads'))
$ErrorActionPreference = 'Stop'
Import-Module ExchangeOnlineManagement -ErrorAction Stop
Connect-ExchangeOnline -ShowBanner:$false
if (-not (Test-Path $OutputPath)) { New-Item -ItemType Directory -Path $OutputPath -Force | Out-Null }
$report = foreach ($room in Get-Mailbox -RecipientTypeDetails RoomMailbox,EquipmentMailbox -ResultSize Unlimited) {
    $cal = Get-CalendarProcessing -Identity $room.Identity
    [pscustomobject]@{
        Name = $room.DisplayName; PrimarySmtpAddress = $room.PrimarySmtpAddress
        Capacity = $room.ResourceCapacity; AutomateProcessing = $cal.AutomateProcessing
        BookingWindowDays = $cal.BookingWindowInDays; AllowConflicts = $cal.AllowConflicts
    }
}
$out = Join-Path $OutputPath "RoomMailboxes_$((Get-Date).ToString('yyyyMMdd_HHmm')).csv"
$report | Export-Csv $out -NoTypeInformation -Encoding UTF8
Write-Host "Saved $($report.Count) rooms to $out" -ForegroundColor Green
Disconnect-ExchangeOnline -Confirm:$false
