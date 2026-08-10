<#
.SYNOPSIS
    Export Intune configuration and compliance policies to JSON files.
.DESCRIPTION
    Retrieves device configuration and compliance policies via Graph and writes each
    to a JSON file for backup or documentation.
.PARAMETER OutputPath
    Directory for the JSON exports. Defaults to Downloads\IntunePolicies.
.NOTES
    Author  : Uzair Ahmad
    Requires: Microsoft.Graph.DeviceManagement
    Scopes  : DeviceManagementConfiguration.Read.All
# TAG: content
.EXAMPLE
    .\Export-IntunePolicies.ps1
#>
[CmdletBinding()]
param([string]$OutputPath = (Join-Path $env:USERPROFILE 'Downloads\IntunePolicies'))
$ErrorActionPreference = 'Stop'
Import-Module Microsoft.Graph.DeviceManagement -ErrorAction Stop
Connect-MgGraph -Scopes 'DeviceManagementConfiguration.Read.All' -NoWelcome
New-Item -ItemType Directory -Path $OutputPath -Force | Out-Null
$sanitize = { param($n) ($n -replace '[\\/:*?"<>|]','_') }
Get-MgDeviceManagementDeviceConfiguration -All | ForEach-Object {
    $file = Join-Path $OutputPath ("Config_" + (& $sanitize $_.DisplayName) + ".json")
    $_ | ConvertTo-Json -Depth 10 | Out-File $file -Encoding UTF8
}
Get-MgDeviceManagementDeviceCompliancePolicy -All | ForEach-Object {
    $file = Join-Path $OutputPath ("Compliance_" + (& $sanitize $_.DisplayName) + ".json")
    $_ | ConvertTo-Json -Depth 10 | Out-File $file -Encoding UTF8
}
Write-Host "Exported Intune policies to $OutputPath" -ForegroundColor Green
Disconnect-MgGraph | Out-Null
