<#
.SYNOPSIS
    Export GDAP (granular delegated admin) relationships and their roles.
.DESCRIPTION
    Lists delegated admin relationships via Graph with status, duration, and assigned
    Entra roles, for partner governance and audits.
.PARAMETER OutputPath
    Directory for the report. Defaults to Downloads.
.NOTES
    Author  : Uzair Ahmad
    Requires: Microsoft.Graph
    Scopes  : DelegatedAdminRelationship.Read.All
# TAG: content
.EXAMPLE
    .\Get-GDAPRelationships.ps1
#>
[CmdletBinding()]
param([string]$OutputPath = (Join-Path $env:USERPROFILE 'Downloads'))
$ErrorActionPreference = 'Stop'
Connect-MgGraph -Scopes 'DelegatedAdminRelationship.Read.All' -NoWelcome
if (-not (Test-Path $OutputPath)) { New-Item -ItemType Directory -Path $OutputPath -Force | Out-Null }
$uri = 'https://graph.microsoft.com/v1.0/tenantRelationships/delegatedAdminRelationships'
$rels = (Invoke-MgGraphRequest -Method GET -Uri $uri).value
$report = foreach ($r in $rels) {
    [pscustomobject]@{
        DisplayName = $r.displayName; Customer = $r.customer.displayName
        Status = $r.status; Duration = $r.duration
        Roles = ($r.accessDetails.unifiedRoles.roleDefinitionId -join ';')
    }
}
$out = Join-Path $OutputPath "GDAP_Relationships_$((Get-Date).ToString('yyyyMMdd_HHmm')).csv"
$report | Export-Csv $out -NoTypeInformation -Encoding UTF8
Write-Host "Saved $($report.Count) relationships to $out" -ForegroundColor Green
Disconnect-MgGraph | Out-Null
