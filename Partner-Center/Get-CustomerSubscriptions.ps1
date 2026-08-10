<#
.SYNOPSIS
    Export all CSP customers and their subscriptions from Partner Center.
.DESCRIPTION
    Uses the Partner Center PowerShell module (app-only auth) to list every customer
    and their subscriptions. Credentials are supplied at runtime, never hardcoded.
.PARAMETER ApplicationId
    Partner Center app (client) ID.
.PARAMETER TenantId
    Partner tenant ID.
.PARAMETER OutputPath
    Directory for the report. Defaults to Downloads.
.NOTES
    Author  : Uzair Ahmad
    Requires: PartnerCenter
    Permission: Partner Center admin agent
# TAG: content
.EXAMPLE
    .\Get-CustomerSubscriptions.ps1 -ApplicationId '<client-id>' -TenantId '<tenant-id>'
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$ApplicationId,
    [Parameter(Mandatory)][string]$TenantId,
    [string]$OutputPath = (Join-Path $env:USERPROFILE 'Downloads')
)
$ErrorActionPreference = 'Stop'
Import-Module PartnerCenter -ErrorAction Stop
# Prompt for the app secret securely; do not hardcode.
$cred = Get-Credential -UserName $ApplicationId -Message 'Enter Partner Center app secret as password'
Connect-PartnerCenter -ApplicationId $ApplicationId -Credential $cred -TenantId $TenantId | Out-Null
if (-not (Test-Path $OutputPath)) { New-Item -ItemType Directory -Path $OutputPath -Force | Out-Null }
$report = New-Object System.Collections.Generic.List[object]
foreach ($c in Get-PartnerCustomer) {
    foreach ($s in Get-PartnerCustomerSubscription -CustomerId $c.CustomerId) {
        $report.Add([pscustomobject]@{
            Customer = $c.Name; Domain = $c.Domain
            Subscription = $s.OfferName; Status = $s.Status; Quantity = $s.Quantity
        })
    }
}
$out = Join-Path $OutputPath "CSP_Subscriptions_$((Get-Date).ToString('yyyyMMdd_HHmm')).csv"
$report | Export-Csv $out -NoTypeInformation -Encoding UTF8
Write-Host "Saved $($report.Count) rows to $out" -ForegroundColor Green
