<#
.SYNOPSIS
    Disable self-service purchase for all applicable Microsoft 365 products.
.DESCRIPTION
    Iterates MSCommerce self-service purchase policies and sets each to Disabled.
.NOTES
    Author  : Uzair Ahmad
    Requires: MSCommerce
    Permission: Billing Administrator / Global Administrator
# TAG: content
.EXAMPLE
    .\Disable-SelfServicePurchase.ps1
#>
[CmdletBinding(SupportsShouldProcess)]
param()
$ErrorActionPreference = 'Stop'
Import-Module MSCommerce -ErrorAction Stop
Connect-MSCommerce
Get-MSCommerceProductPolicies -PolicyId AllowSelfServicePurchase | ForEach-Object {
    if ($_.PolicyValue -ne 'Disabled' -and $PSCmdlet.ShouldProcess($_.ProductName, 'Disable SSP')) {
        Update-MSCommerceProductPolicy -PolicyId AllowSelfServicePurchase -ProductId $_.ProductId -Enabled $false
        Write-Host "Disabled SSP: $($_.ProductName)" -ForegroundColor Green
    }
}
