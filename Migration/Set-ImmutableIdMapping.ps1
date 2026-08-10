<#
.SYNOPSIS
    Hard-match cloud users to on-prem/source identities by setting ImmutableId.
.DESCRIPTION
    Reads a CSV mapping cloud UPNs to a source ImmutableId (Base64 of the AD ObjectGUID)
    and stamps OnPremisesImmutableId via Graph so directory sync can hard-match them.
.PARAMETER CsvPath
    CSV with 'UserPrincipalName' and 'ImmutableId' columns.
.NOTES
    Author  : Uzair Ahmad
    Requires: Microsoft.Graph.Users
    Scopes  : User.ReadWrite.All
# TAG: content
.EXAMPLE
    .\Set-ImmutableIdMapping.ps1 -CsvPath .\hardmatch.csv
#>
[CmdletBinding(SupportsShouldProcess)]
param([Parameter(Mandatory)][ValidateScript({ Test-Path $_ })][string]$CsvPath)
$ErrorActionPreference = 'Stop'
Import-Module Microsoft.Graph.Users -ErrorAction Stop
Connect-MgGraph -Scopes 'User.ReadWrite.All' -NoWelcome
foreach ($row in Import-Csv $CsvPath) {
    try {
        if ($PSCmdlet.ShouldProcess($row.UserPrincipalName, 'Set ImmutableId')) {
            Update-MgUser -UserId $row.UserPrincipalName -OnPremisesImmutableId $row.ImmutableId
            Write-Host "Mapped: $($row.UserPrincipalName)" -ForegroundColor Green
        }
    } catch { Write-Warning "Failed for $($row.UserPrincipalName): $($_.Exception.Message)" }
}
Disconnect-MgGraph | Out-Null
