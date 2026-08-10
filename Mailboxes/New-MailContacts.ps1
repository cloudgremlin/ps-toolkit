<#
.SYNOPSIS
    Create external mail contacts in bulk from a CSV.
.DESCRIPTION
    Creates a mail contact for each row and optionally adds it to a distribution group.
.PARAMETER CsvPath
    CSV with 'Name', 'ExternalEmailAddress', optional 'AddToGroup'.
.NOTES
    Author  : Uzair Ahmad
    Requires: ExchangeOnlineManagement
    Permission: Exchange Administrator
# TAG: content
.EXAMPLE
    .\New-MailContacts.ps1 -CsvPath .\contacts.csv
#>
[CmdletBinding(SupportsShouldProcess)]
param([Parameter(Mandatory)][ValidateScript({ Test-Path $_ })][string]$CsvPath)
$ErrorActionPreference = 'Stop'
Import-Module ExchangeOnlineManagement -ErrorAction Stop
Connect-ExchangeOnline -ShowBanner:$false
foreach ($row in Import-Csv $CsvPath) {
    try {
        if ($PSCmdlet.ShouldProcess($row.ExternalEmailAddress, 'Create contact')) {
            New-MailContact -Name $row.Name -ExternalEmailAddress $row.ExternalEmailAddress -ErrorAction Stop | Out-Null
            if ($row.AddToGroup) { Add-DistributionGroupMember -Identity $row.AddToGroup -Member $row.ExternalEmailAddress -ErrorAction SilentlyContinue }
            Write-Host "Created contact: $($row.ExternalEmailAddress)" -ForegroundColor Green
        }
    } catch { Write-Warning "Failed for $($row.ExternalEmailAddress): $($_.Exception.Message)" }
}
Disconnect-ExchangeOnline -Confirm:$false
