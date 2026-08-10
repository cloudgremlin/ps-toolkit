<#
.SYNOPSIS
    Create Microsoft 365 users in bulk from a CSV via Microsoft Graph.
.DESCRIPTION
    Reads a CSV and creates each user with display name, department, job title,
    usage location, and a forced-change password. Logs results to CSV.
.PARAMETER CsvPath
    CSV with columns: UserPrincipalName, DisplayName, MailNickname, FirstName,
    LastName, Department, JobTitle, Password.
.PARAMETER UsageLocation
    Two-letter usage location (default 'US').
.PARAMETER OutputPath
    Directory for the result log. Defaults to Downloads.
.NOTES
    Author  : Uzair Ahmad
    Requires: Microsoft.Graph.Users
    Scopes  : User.ReadWrite.All
# TAG: content
.EXAMPLE
    .\New-BulkUsers.ps1 -CsvPath .\newusers.csv -UsageLocation US
#>
[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory)][ValidateScript({ Test-Path $_ })][string]$CsvPath,
    [string]$UsageLocation = 'US',
    [string]$OutputPath = (Join-Path $env:USERPROFILE 'Downloads')
)
$ErrorActionPreference = 'Stop'
Import-Module Microsoft.Graph.Users -ErrorAction Stop
Connect-MgGraph -Scopes 'User.ReadWrite.All' -NoWelcome
if (-not (Test-Path $OutputPath)) { New-Item -ItemType Directory -Path $OutputPath -Force | Out-Null }

$log = foreach ($u in Import-Csv $CsvPath) {
    try {
        $pwProfile = @{ Password = $u.Password; ForceChangePasswordNextSignIn = $true }
        if ($PSCmdlet.ShouldProcess($u.UserPrincipalName, 'Create user')) {
            New-MgUser -AccountEnabled -DisplayName $u.DisplayName `
                -UserPrincipalName $u.UserPrincipalName -MailNickname $u.MailNickname `
                -GivenName $u.FirstName -Surname $u.LastName `
                -Department $u.Department -JobTitle $u.JobTitle `
                -UsageLocation $UsageLocation -PasswordProfile $pwProfile | Out-Null
            Write-Host "Created: $($u.UserPrincipalName)" -ForegroundColor Green
            [pscustomobject]@{ UPN = $u.UserPrincipalName; Status = 'Created'; Error = '' }
        }
    } catch { [pscustomobject]@{ UPN = $u.UserPrincipalName; Status = 'Failed'; Error = $_.Exception.Message } }
}
$out = Join-Path $OutputPath "NewUsers_Log_$((Get-Date).ToString('yyyyMMdd_HHmm')).csv"
$log | Export-Csv $out -NoTypeInformation -Encoding UTF8
Write-Host "Log: $out" -ForegroundColor Green
Disconnect-MgGraph | Out-Null
