<#
.SYNOPSIS
    Update user job info, department, employee ID, and manager from a CSV.
.DESCRIPTION
    For each row, updates department, company, job title, city, employee ID, and
    sets the manager relationship via Microsoft Graph.
.PARAMETER CsvPath
    CSV with columns: UserPrincipalName, Department, CompanyName, JobTitle, City,
    EmployeeId, ManagerUpn.
.NOTES
    Author  : Uzair Ahmad
    Requires: Microsoft.Graph.Users
    Scopes  : User.ReadWrite.All
# TAG: content
.EXAMPLE
    .\Update-UserAttributes.ps1 -CsvPath .\hr-feed.csv
#>
[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory)][ValidateScript({ Test-Path $_ })][string]$CsvPath
)
$ErrorActionPreference = 'Stop'
Import-Module Microsoft.Graph.Users -ErrorAction Stop
Connect-MgGraph -Scopes 'User.ReadWrite.All' -NoWelcome
foreach ($u in Import-Csv $CsvPath) {
    try {
        if ($PSCmdlet.ShouldProcess($u.UserPrincipalName, 'Update attributes')) {
            Update-MgUser -UserId $u.UserPrincipalName -Department $u.Department `
                -CompanyName $u.CompanyName -JobTitle $u.JobTitle -City $u.City `
                -EmployeeId $u.EmployeeId
            if ($u.ManagerUpn) {
                $mgr = Get-MgUser -UserId $u.ManagerUpn
                $ref = @{ '@odata.id' = "https://graph.microsoft.com/v1.0/users/$($mgr.Id)" }
                Set-MgUserManagerByRef -UserId $u.UserPrincipalName -BodyParameter $ref
            }
            Write-Host "Updated: $($u.UserPrincipalName)" -ForegroundColor Green
        }
    } catch { Write-Warning "Failed for $($u.UserPrincipalName): $($_.Exception.Message)" }
}
Disconnect-MgGraph | Out-Null
