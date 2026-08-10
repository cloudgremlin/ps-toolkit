<#
.SYNOPSIS
    Report per-user MFA / authentication method registration state.
.DESCRIPTION
    Uses Graph to list registered authentication methods per user and flags accounts
    with no strong method registered. Export to CSV for follow-up.
.PARAMETER OutputPath
    Directory for the report. Defaults to Downloads.
.NOTES
    Author  : Uzair Ahmad
    Requires: Microsoft.Graph.Identity.Signins, Microsoft.Graph.Users
    Scopes  : UserAuthenticationMethod.Read.All, User.Read.All
# TAG: content
.EXAMPLE
    .\Enforce-MFA.ps1 -OutputPath 'D:\Reports'
#>
[CmdletBinding()]
param(
    [string]$OutputPath = (Join-Path $env:USERPROFILE 'Downloads')
)
$ErrorActionPreference = 'Stop'
Import-Module Microsoft.Graph.Identity.Signins, Microsoft.Graph.Users -ErrorAction Stop
Connect-MgGraph -Scopes 'UserAuthenticationMethod.Read.All','User.Read.All' -NoWelcome
if (-not (Test-Path $OutputPath)) { New-Item -ItemType Directory -Path $OutputPath -Force | Out-Null }

$report = foreach ($user in Get-MgUser -All -Property UserPrincipalName,Id) {
    $methods = Get-MgUserAuthenticationMethod -UserId $user.Id
    $types = $methods.AdditionalProperties.'@odata.type' -replace '#microsoft.graph.',''
    $strong = $types | Where-Object { $_ -match 'microsoftAuthenticator|fido2|phone|softwareOath|windowsHello' }
    [pscustomobject]@{
        UserPrincipalName = $user.UserPrincipalName
        Methods           = ($types -join '; ')
        HasStrongMethod   = [bool]$strong
    }
}
$out = Join-Path $OutputPath "MFA_Registration_$((Get-Date).ToString('yyyyMMdd_HHmm')).csv"
$report | Export-Csv $out -NoTypeInformation -Encoding UTF8
Write-Host "Saved: $out" -ForegroundColor Green
Disconnect-MgGraph | Out-Null
