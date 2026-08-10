<#
.SYNOPSIS
    Create Microsoft Teams in bulk from a CSV.
.DESCRIPTION
    Creates each Team with display name, description, visibility, and an owner.
.PARAMETER CsvPath
    CSV with 'DisplayName', 'Description', 'Visibility' (Public|Private), 'Owner'.
.NOTES
    Author  : Uzair Ahmad
    Requires: MicrosoftTeams
    Permission: Teams Administrator
# TAG: content
.EXAMPLE
    .\New-Teams.ps1 -CsvPath .\teams.csv
#>
[CmdletBinding(SupportsShouldProcess)]
param([Parameter(Mandatory)][ValidateScript({ Test-Path $_ })][string]$CsvPath)
$ErrorActionPreference = 'Stop'
Import-Module MicrosoftTeams -ErrorAction Stop
Connect-MicrosoftTeams | Out-Null
foreach ($row in Import-Csv $CsvPath) {
    try {
        if ($PSCmdlet.ShouldProcess($row.DisplayName, 'Create team')) {
            New-Team -DisplayName $row.DisplayName -Description $row.Description `
                -Visibility $row.Visibility -Owner $row.Owner | Out-Null
            Write-Host "Created team: $($row.DisplayName)" -ForegroundColor Green
        }
    } catch { Write-Warning "Failed for $($row.DisplayName): $($_.Exception.Message)" }
}
Disconnect-MicrosoftTeams | Out-Null
