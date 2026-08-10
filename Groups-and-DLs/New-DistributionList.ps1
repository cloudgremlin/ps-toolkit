<#
.SYNOPSIS
    Create distribution lists in bulk and populate initial members.
.DESCRIPTION
    Creates each DL from a CSV and optionally adds members and sets an owner.
.PARAMETER CsvPath
    CSV with 'Name', 'Alias', 'PrimarySmtpAddress', optional 'Owner', optional 'Members'.
.NOTES
    Author  : Uzair Ahmad
    Requires: ExchangeOnlineManagement
    Permission: Exchange Administrator
# TAG: content
.EXAMPLE
    .\New-DistributionList.ps1 -CsvPath .\dls.csv
#>
[CmdletBinding(SupportsShouldProcess)]
param([Parameter(Mandatory)][ValidateScript({ Test-Path $_ })][string]$CsvPath)
$ErrorActionPreference = 'Stop'
Import-Module ExchangeOnlineManagement -ErrorAction Stop
Connect-ExchangeOnline -ShowBanner:$false
foreach ($row in Import-Csv $CsvPath) {
    try {
        if ($PSCmdlet.ShouldProcess($row.PrimarySmtpAddress, 'Create DL')) {
            $p = @{ Name=$row.Name; Alias=$row.Alias; PrimarySmtpAddress=$row.PrimarySmtpAddress }
            if ($row.Owner) { $p['ManagedBy'] = $row.Owner }
            New-DistributionGroup @p | Out-Null
            foreach ($m in ($row.Members -split ';' | Where-Object { $_ })) {
                Add-DistributionGroupMember -Identity $row.PrimarySmtpAddress -Member $m.Trim() -ErrorAction SilentlyContinue
            }
            Write-Host "Created DL: $($row.PrimarySmtpAddress)" -ForegroundColor Green
        }
    } catch { Write-Warning "Failed for $($row.PrimarySmtpAddress): $($_.Exception.Message)" }
}
Disconnect-ExchangeOnline -Confirm:$false
