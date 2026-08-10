<#
.SYNOPSIS
    Block sign-in for a list of users from a CSV.
.DESCRIPTION
    Disables the account (blocks sign-in) for each UPN in the CSV via Microsoft Graph.
.PARAMETER CsvPath
    CSV with a 'UserPrincipalName' column.
.NOTES
    Author  : Uzair Ahmad
    Requires: Microsoft.Graph.Users
    Scopes  : User.ReadWrite.All
# TAG: content
.EXAMPLE
    .\Block-UserSignIn.ps1 -CsvPath .\users.csv
#>
[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory)][ValidateScript({ Test-Path $_ })][string]$CsvPath
)
$ErrorActionPreference = 'Stop'
Import-Module Microsoft.Graph.Users -ErrorAction Stop
Connect-MgGraph -Scopes 'User.ReadWrite.All' -NoWelcome
foreach ($user in Import-Csv $CsvPath) {
    $upn = $user.UserPrincipalName
    if ([string]::IsNullOrWhiteSpace($upn)) { continue }
    try {
        if ($PSCmdlet.ShouldProcess($upn, 'Block sign-in')) {
            Update-MgUser -UserId $upn -AccountEnabled:$false
            Write-Host "Blocked: $upn" -ForegroundColor Green
        }
    } catch { Write-Warning "Failed for ${upn}: $($_.Exception.Message)" }
}
Disconnect-MgGraph | Out-Null
