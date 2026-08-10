<#
.SYNOPSIS
    Delete Microsoft 365 users in bulk from a CSV.
.DESCRIPTION
    Removes each user listed in the CSV via Microsoft Graph. Supports -WhatIf.
.PARAMETER CsvPath
    CSV with a 'UserPrincipalName' column.
.NOTES
    Author  : Uzair Ahmad
    Requires: Microsoft.Graph.Users
    Scopes  : User.ReadWrite.All
# TAG: content
.EXAMPLE
    .\Remove-BulkUsers.ps1 -CsvPath .\leavers.csv -WhatIf
#>
[CmdletBinding(SupportsShouldProcess, ConfirmImpact='High')]
param(
    [Parameter(Mandatory)][ValidateScript({ Test-Path $_ })][string]$CsvPath
)
$ErrorActionPreference = 'Stop'
Import-Module Microsoft.Graph.Users -ErrorAction Stop
Connect-MgGraph -Scopes 'User.ReadWrite.All' -NoWelcome
foreach ($u in Import-Csv $CsvPath) {
    $upn = $u.UserPrincipalName
    if ([string]::IsNullOrWhiteSpace($upn)) { continue }
    try {
        if ($PSCmdlet.ShouldProcess($upn, 'Delete user')) {
            Remove-MgUser -UserId $upn -Confirm:$false
            Write-Host "Deleted: $upn" -ForegroundColor Yellow
        }
    } catch { Write-Warning "Failed for ${upn}: $($_.Exception.Message)" }
}
Disconnect-MgGraph | Out-Null
