<#
.SYNOPSIS
    Reset passwords for a list of users from a CSV.
.DESCRIPTION
    Sets a new password (force-change on next sign-in) for each user via Graph.
.PARAMETER CsvPath
    CSV with 'UserPrincipalName' and 'NewPassword' columns.
.NOTES
    Author  : Uzair Ahmad
    Requires: Microsoft.Graph.Users
    Scopes  : User.ReadWrite.All, Directory.AccessAsUser.All
# TAG: content
.EXAMPLE
    .\Reset-BulkPassword.ps1 -CsvPath .\resets.csv
#>
[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory)][ValidateScript({ Test-Path $_ })][string]$CsvPath
)
$ErrorActionPreference = 'Stop'
Import-Module Microsoft.Graph.Users -ErrorAction Stop
Connect-MgGraph -Scopes 'User.ReadWrite.All','Directory.AccessAsUser.All' -NoWelcome
foreach ($u in Import-Csv $CsvPath) {
    try {
        $body = @{ passwordProfile = @{ forceChangePasswordNextSignIn = $true; password = $u.NewPassword } }
        if ($PSCmdlet.ShouldProcess($u.UserPrincipalName, 'Reset password')) {
            Update-MgUser -UserId $u.UserPrincipalName -BodyParameter $body
            Write-Host "Reset: $($u.UserPrincipalName)" -ForegroundColor Green
        }
    } catch { Write-Warning "Failed for $($u.UserPrincipalName): $($_.Exception.Message)" }
}
Disconnect-MgGraph | Out-Null
