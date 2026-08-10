<#
.SYNOPSIS
    Grant an admin temporary Site Collection Admin rights on user OneDrive sites.
.DESCRIPTION
    For each personal site in a CSV, adds the specified admin as Site Collection
    Administrator (for offboarding/data recovery). Remove access afterward.
.PARAMETER AdminUrl
    SharePoint admin center URL.
.PARAMETER AdminUpn
    Admin account to grant access to.
.PARAMETER CsvPath
    CSV with a 'SiteUrl' column (OneDrive personal site URLs).
.NOTES
    Author  : Uzair Ahmad
    Requires: Microsoft.Online.SharePoint.PowerShell
    Permission: SharePoint Administrator
# TAG: content
.EXAMPLE
    .\Grant-OneDriveAdminAccess.ps1 -AdminUrl 'https://contoso-admin.sharepoint.com' -AdminUpn admin@contoso.com -CsvPath .\sites.csv
#>
[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory)][string]$AdminUrl,
    [Parameter(Mandatory)][string]$AdminUpn,
    [Parameter(Mandatory)][ValidateScript({ Test-Path $_ })][string]$CsvPath
)
$ErrorActionPreference = 'Stop'
Import-Module Microsoft.Online.SharePoint.PowerShell -ErrorAction Stop
Connect-SPOService -Url $AdminUrl
foreach ($row in Import-Csv $CsvPath) {
    try {
        if ($PSCmdlet.ShouldProcess($row.SiteUrl, "Grant $AdminUpn")) {
            Set-SPOUser -Site $row.SiteUrl -LoginName $AdminUpn -IsSiteCollectionAdmin $true | Out-Null
            Write-Host "Granted on: $($row.SiteUrl)" -ForegroundColor Green
        }
    } catch { Write-Warning "Failed for $($row.SiteUrl): $($_.Exception.Message)" }
}
