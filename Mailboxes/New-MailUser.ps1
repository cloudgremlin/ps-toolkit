<#
.SYNOPSIS
    Create mail users (mail-enabled external identities) in bulk.
.DESCRIPTION
    Creates a mail user for each row with an external address and a secure password.
    Password is supplied interactively or via SecureString, never hardcoded.
.PARAMETER CsvPath
    CSV with 'Name', 'ExternalEmailAddress', 'MicrosoftOnlineServicesID', 'Alias'.
.PARAMETER Password
    SecureString password applied to created mail users.
.NOTES
    Author  : Uzair Ahmad
    Requires: ExchangeOnlineManagement
    Permission: Exchange Administrator
# TAG: content
.EXAMPLE
    .\New-MailUser.ps1 -CsvPath .\mailusers.csv -Password (Read-Host -AsSecureString)
#>
[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory)][ValidateScript({ Test-Path $_ })][string]$CsvPath,
    [Parameter(Mandatory)][SecureString]$Password
)
$ErrorActionPreference = 'Stop'
Import-Module ExchangeOnlineManagement -ErrorAction Stop
Connect-ExchangeOnline -ShowBanner:$false
foreach ($row in Import-Csv $CsvPath) {
    try {
        if ($PSCmdlet.ShouldProcess($row.MicrosoftOnlineServicesID, 'Create mail user')) {
            New-MailUser -Name $row.Name -ExternalEmailAddress $row.ExternalEmailAddress `
                -MicrosoftOnlineServicesID $row.MicrosoftOnlineServicesID -Alias $row.Alias `
                -Password $Password -ErrorAction Stop | Out-Null
            Write-Host "Created mail user: $($row.MicrosoftOnlineServicesID)" -ForegroundColor Green
        }
    } catch { Write-Warning "Failed for $($row.MicrosoftOnlineServicesID): $($_.Exception.Message)" }
}
Disconnect-ExchangeOnline -Confirm:$false
