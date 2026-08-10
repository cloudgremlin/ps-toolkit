<#
.SYNOPSIS
    Recreate distribution groups and populate members from an export CSV.
.DESCRIPTION
    Companion to Export-DistributionGroups.ps1. Creates each group (if missing) and
    adds members from the semicolon-separated 'Members' column.
.PARAMETER CsvPath
    CSV produced by Export-DistributionGroups.ps1.
.NOTES
    Author  : Uzair Ahmad
    Requires: ExchangeOnlineManagement
    Permission: Exchange Administrator
# TAG: content
.EXAMPLE
    .\Import-DistributionGroups.ps1 -CsvPath .\DistributionGroups.csv
#>
[CmdletBinding(SupportsShouldProcess)]
param([Parameter(Mandatory)][ValidateScript({ Test-Path $_ })][string]$CsvPath)
$ErrorActionPreference = 'Stop'
Import-Module ExchangeOnlineManagement -ErrorAction Stop
Connect-ExchangeOnline -ShowBanner:$false
foreach ($g in Import-Csv $CsvPath) {
    try {
        if (-not (Get-DistributionGroup -Identity $g.PrimarySmtpAddress -ErrorAction SilentlyContinue)) {
            if ($PSCmdlet.ShouldProcess($g.PrimarySmtpAddress, 'Create DL')) {
                New-DistributionGroup -Name $g.DisplayName -Alias $g.Alias -PrimarySmtpAddress $g.PrimarySmtpAddress | Out-Null
            }
        }
        foreach ($m in ($g.Members -split ';' | Where-Object { $_ })) {
            Add-DistributionGroupMember -Identity $g.PrimarySmtpAddress -Member $m.Trim() -ErrorAction SilentlyContinue
        }
        Write-Host "Imported: $($g.PrimarySmtpAddress)" -ForegroundColor Green
    } catch { Write-Warning "Failed for $($g.PrimarySmtpAddress): $($_.Exception.Message)" }
}
Disconnect-ExchangeOnline -Confirm:$false
