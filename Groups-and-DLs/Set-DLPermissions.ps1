<#
.SYNOPSIS
    Configure "send as" and manage permissions on distribution lists.
.DESCRIPTION
    Grants SendAs to trustees and/or sets managers (ManagedBy) on DLs from a CSV.
.PARAMETER CsvPath
    CSV with 'Group', optional 'SendAsTrustee', optional 'Manager' columns.
.NOTES
    Author  : Uzair Ahmad
    Requires: ExchangeOnlineManagement
    Permission: Exchange Administrator
# TAG: content
.EXAMPLE
    .\Set-DLPermissions.ps1 -CsvPath .\dlperms.csv
#>
[CmdletBinding(SupportsShouldProcess)]
param([Parameter(Mandatory)][ValidateScript({ Test-Path $_ })][string]$CsvPath)
$ErrorActionPreference = 'Stop'
Import-Module ExchangeOnlineManagement -ErrorAction Stop
Connect-ExchangeOnline -ShowBanner:$false
foreach ($row in Import-Csv $CsvPath) {
    try {
        if ($row.SendAsTrustee) { Add-RecipientPermission -Identity $row.Group -Trustee $row.SendAsTrustee -AccessRights SendAs -Confirm:$false | Out-Null }
        if ($row.Manager)       { Set-DistributionGroup -Identity $row.Group -ManagedBy @{ add = $row.Manager } }
        Write-Host "Updated DL perms: $($row.Group)" -ForegroundColor Green
    } catch { Write-Warning "Failed for $($row.Group): $($_.Exception.Message)" }
}
Disconnect-ExchangeOnline -Confirm:$false
