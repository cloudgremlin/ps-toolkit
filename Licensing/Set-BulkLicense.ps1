<#
.SYNOPSIS
    Bulk assign and/or remove Microsoft 365 licenses for users listed in a CSV.

.DESCRIPTION
    Connects to Microsoft Graph, then for each user in the CSV adds the specified
    SKU and optionally removes another SKU. Supports disabling individual service
    plans on the SKU being added. Replaces a whole family of one-off license
    scripts (assign, swap, disable-plan variants).

.PARAMETER CsvPath
    Path to a CSV containing at least a 'UserPrincipalName' column.

.PARAMETER AddSkuPartNumber
    SkuPartNumber of the license to add (e.g. 'SPE_E3'). Optional.

.PARAMETER RemoveSkuPartNumber
    SkuPartNumber of the license to remove. Optional.

.PARAMETER DisabledPlans
    One or more ServicePlanName values to disable on the added SKU. Optional.

.PARAMETER UsageLocation
    Two-letter usage location applied to each user before licensing (e.g. 'US').

.PARAMETER TenantId
    Optional tenant domain or GUID to target a specific tenant on connect.

.NOTES
    Author  : Uzair Ahmad
    Requires: Microsoft.Graph
    Scopes  : User.ReadWrite.All, Organization.Read.All
    Permission: User Administrator (or higher)
# TAG: content

.EXAMPLE
    .\Set-BulkLicense.ps1 -CsvPath .\users.csv -AddSkuPartNumber 'SPE_E3' -UsageLocation 'US'

.EXAMPLE
    .\Set-BulkLicense.ps1 -CsvPath .\users.csv -AddSkuPartNumber 'SPE_E5' -RemoveSkuPartNumber 'SPE_E3' -DisabledPlans 'SWAY','YAMMER_ENTERPRISE'
#>
[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory)]
    [ValidateScript({ Test-Path $_ })]
    [string]$CsvPath,

    [string]$AddSkuPartNumber,
    [string]$RemoveSkuPartNumber,
    [string[]]$DisabledPlans = @(),
    [string]$UsageLocation = 'US',
    [string]$TenantId
)

$ErrorActionPreference = 'Stop'

Import-Module Microsoft.Graph.Users -ErrorAction Stop
$connectParams = @{ Scopes = 'User.ReadWrite.All','Organization.Read.All'; NoWelcome = $true }
if ($TenantId) { $connectParams['TenantId'] = $TenantId }
Connect-MgGraph @connectParams

$skus = Get-MgSubscribedSku -All
$addSku    = if ($AddSkuPartNumber)    { $skus | Where-Object SkuPartNumber -eq $AddSkuPartNumber }    else { $null }
$removeSku = if ($RemoveSkuPartNumber) { $skus | Where-Object SkuPartNumber -eq $RemoveSkuPartNumber } else { $null }

if ($AddSkuPartNumber -and -not $addSku)       { throw "Add SKU '$AddSkuPartNumber' not found in tenant." }
if ($RemoveSkuPartNumber -and -not $removeSku) { throw "Remove SKU '$RemoveSkuPartNumber' not found in tenant." }

$disabledPlanIds = @()
if ($DisabledPlans.Count -gt 0 -and $addSku) {
    $disabledPlanIds = $addSku.ServicePlans |
        Where-Object ServicePlanName -in $DisabledPlans |
        Select-Object -ExpandProperty ServicePlanId
}

$addLicenses = @()
if ($addSku) {
    $entry = @{ SkuId = $addSku.SkuId }
    if ($disabledPlanIds.Count -gt 0) { $entry['DisabledPlans'] = $disabledPlanIds }
    $addLicenses = @($entry)
}
$removeLicenses = if ($removeSku) { @($removeSku.SkuId) } else { @() }

$users = Import-Csv -Path $CsvPath
foreach ($user in $users) {
    $upn = $user.UserPrincipalName
    if ([string]::IsNullOrWhiteSpace($upn)) { continue }
    try {
        if ($UsageLocation) {
            Update-MgUser -UserId $upn -UsageLocation $UsageLocation
        }
        if ($PSCmdlet.ShouldProcess($upn, "Set license")) {
            Set-MgUserLicense -UserId $upn -AddLicenses $addLicenses -RemoveLicenses $removeLicenses | Out-Null
            Write-Host "Licensed: $upn" -ForegroundColor Green
        }
    }
    catch {
        Write-Warning "Failed for ${upn}: $($_.Exception.Message)"
    }
}

Disconnect-MgGraph | Out-Null
