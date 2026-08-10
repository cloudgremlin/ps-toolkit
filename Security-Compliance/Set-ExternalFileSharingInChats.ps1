<#
.SYNOPSIS
    Control external file sharing in Teams chats via the client policy.
.DESCRIPTION
    Enables or disables file sharing with external users in one-to-one and group chats.
.PARAMETER Allow
    $true to allow, $false to block. Default $false.
.NOTES
    Author  : Uzair Ahmad
    Requires: MicrosoftTeams
    Permission: Teams Administrator
# TAG: content
.EXAMPLE
    .\Set-ExternalFileSharingInChats.ps1 -Allow:$false
#>
[CmdletBinding(SupportsShouldProcess)]
param([bool]$Allow = $false)
$ErrorActionPreference = 'Stop'
Import-Module MicrosoftTeams -ErrorAction Stop
Connect-MicrosoftTeams | Out-Null
if ($PSCmdlet.ShouldProcess('Global client policy', "Set external file sharing = $Allow")) {
    Set-CsTeamsClientConfiguration -Identity Global -AllowDropBox $Allow -AllowBox $Allow -AllowGoogleDrive $Allow -AllowShareFile $Allow
    Write-Host "External file-sharing set to $Allow." -ForegroundColor Green
}
Disconnect-MicrosoftTeams | Out-Null
