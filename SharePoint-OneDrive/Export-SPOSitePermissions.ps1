<#
.SYNOPSIS
    Export permissions (owners, members, external users) for SharePoint sites.
.DESCRIPTION
    Connects to SharePoint Online admin, enumerates sites (or a filtered subset), and
    exports site-collection administrators, associated owner/member groups, and any
    external users to CSV. Useful for governance reviews and tenant migrations.
.PARAMETER AdminUrl
    SharePoint Online admin center URL.
.PARAMETER UrlFilter
    Optional wildcard filter (e.g. '*sites/HR*'). Omit for all sites.
.PARAMETER OutputPath
    Directory for the report. Defaults to Downloads.
.NOTES
    Author  : Uzair Ahmad
    Requires: Microsoft.Online.SharePoint.PowerShell
    Permission: SharePoint Administrator
# TAG: content
.EXAMPLE
    .\Export-SPOSitePermissions.ps1 -AdminUrl 'https://contoso-admin.sharepoint.com'
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$AdminUrl,
    [string]$UrlFilter,
    [string]$OutputPath = (Join-Path $env:USERPROFILE 'Downloads')
)
$ErrorActionPreference = 'Stop'
Import-Module Microsoft.Online.SharePoint.PowerShell -ErrorAction Stop
Connect-SPOService -Url $AdminUrl
if (-not (Test-Path $OutputPath)) { New-Item -ItemType Directory -Path $OutputPath -Force | Out-Null }

$sites = if ($UrlFilter) { Get-SPOSite -Limit All -Filter "Url -like '$UrlFilter'" }
         else { Get-SPOSite -Limit All }

$report = New-Object System.Collections.Generic.List[object]
foreach ($site in $sites) {
    try {
        $admins = (Get-SPOUser -Site $site.Url -Limit All | Where-Object IsSiteAdmin).LoginName -join ';'
        $external = (Get-SPOExternalUser -SiteUrl $site.Url -ErrorAction SilentlyContinue).Email -join ';'
        $report.Add([pscustomobject]@{
            SiteUrl            = $site.Url
            Title              = $site.Title
            Owner              = $site.Owner
            SiteAdmins         = $admins
            ExternalUsers      = $external
            StorageUsedMB      = $site.StorageUsageCurrent
            LastModified       = $site.LastContentModifiedDate
        })
    } catch {
        Write-Warning "Skipped $($site.Url): $($_.Exception.Message)"
    }
}
$out = Join-Path $OutputPath "SPO_SitePermissions_$((Get-Date).ToString('yyyyMMdd_HHmm')).csv"
$report | Export-Csv $out -NoTypeInformation -Encoding UTF8
Write-Host "Saved $($report.Count) sites to $out" -ForegroundColor Green
