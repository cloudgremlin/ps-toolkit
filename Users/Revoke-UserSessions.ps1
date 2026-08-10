<#
.SYNOPSIS
    Revoke sign-in sessions (refresh tokens) for users in a CSV.
.DESCRIPTION
    Forces re-authentication by revoking all refresh tokens for each user.
    Often paired with Block-UserSignIn during offboarding.
.PARAMETER CsvPath
    CSV with a 'UserPrincipalName' column.
.NOTES
    Author  : Uzair Ahmad
    Requires: Microsoft.Graph.Users.Actions
    Scopes  : User.ReadWrite.All
# TAG: content
.EXAMPLE
    .\Revoke-UserSessions.ps1 -CsvPath .\users.csv
#>
[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory)][ValidateScript({ Test-Path $_ })][string]$CsvPath
)
$ErrorActionPreference = 'Stop'
Import-Module Microsoft.Graph.Users.Actions -ErrorAction Stop
Connect-MgGraph -Scopes 'User.ReadWrite.All' -NoWelcome
foreach ($u in Import-Csv $CsvPath) {
    try {
        if ($PSCmdlet.ShouldProcess($u.UserPrincipalName, 'Revoke sessions')) {
            Revoke-MgUserSignInSession -UserId $u.UserPrincipalName | Out-Null
            Write-Host "Revoked: $($u.UserPrincipalName)" -ForegroundColor Green
        }
    } catch { Write-Warning "Failed for $($u.UserPrincipalName): $($_.Exception.Message)" }
}
Disconnect-MgGraph | Out-Null
