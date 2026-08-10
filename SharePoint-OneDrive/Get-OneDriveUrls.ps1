<#
.SYNOPSIS
    Resolve OneDrive personal-site URLs for a list of users.
.DESCRIPTION
    For each UPN in a CSV, returns the user's OneDrive for Business site URL via Graph.
.PARAMETER CsvPath
    CSV with 'UserPrincipalName'.
.PARAMETER OutputPath
    Directory for the report. Defaults to Downloads.
.NOTES
    Author  : Uzair Ahmad
    Requires: Microsoft.Graph.Files, Microsoft.Graph.Users
    Scopes  : Sites.Read.All, User.Read.All
# TAG: content
.EXAMPLE
    .\Get-OneDriveUrls.ps1 -CsvPath .\users.csv
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory)][ValidateScript({ Test-Path $_ })][string]$CsvPath,
    [string]$OutputPath = (Join-Path $env:USERPROFILE 'Downloads')
)
$ErrorActionPreference = 'Stop'
Import-Module Microsoft.Graph.Files, Microsoft.Graph.Users -ErrorAction Stop
Connect-MgGraph -Scopes 'Sites.Read.All','User.Read.All' -NoWelcome
if (-not (Test-Path $OutputPath)) { New-Item -ItemType Directory -Path $OutputPath -Force | Out-Null }
$report = foreach ($row in Import-Csv $CsvPath) {
    try {
        $drive = Get-MgUserDefaultDrive -UserId $row.UserPrincipalName
        [pscustomobject]@{ UserPrincipalName = $row.UserPrincipalName; OneDriveUrl = $drive.WebUrl }
    } catch { [pscustomobject]@{ UserPrincipalName = $row.UserPrincipalName; OneDriveUrl = "ERROR: $($_.Exception.Message)" } }
}
$out = Join-Path $OutputPath "OneDrive_URLs_$((Get-Date).ToString('yyyyMMdd_HHmm')).csv"
$report | Export-Csv $out -NoTypeInformation -Encoding UTF8
Write-Host "Saved: $out" -ForegroundColor Green
Disconnect-MgGraph | Out-Null
