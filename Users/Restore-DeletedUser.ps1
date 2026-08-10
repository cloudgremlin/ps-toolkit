<#
.SYNOPSIS
    List and restore soft-deleted (recycle bin) users via Microsoft Graph.
.DESCRIPTION
    Lists deleted directory objects of type user, and optionally restores one by
    UPN or object ID within the 30-day window.
.PARAMETER RestoreId
    Object ID or UPN of the deleted user to restore. Omit to only list.
.NOTES
    Author  : Uzair Ahmad
    Requires: Microsoft.Graph.Identity.DirectoryManagement
    Scopes  : User.ReadWrite.All, Directory.ReadWrite.All
# TAG: content
.EXAMPLE
    .\Restore-DeletedUser.ps1
.EXAMPLE
    .\Restore-DeletedUser.ps1 -RestoreId user@contoso.com
#>
[CmdletBinding(SupportsShouldProcess)]
param(
    [string]$RestoreId
)
$ErrorActionPreference = 'Stop'
Import-Module Microsoft.Graph.Identity.DirectoryManagement -ErrorAction Stop
Connect-MgGraph -Scopes 'User.ReadWrite.All','Directory.ReadWrite.All' -NoWelcome
Get-MgDirectoryDeletedItemAsUser -All |
    Select-Object Id, UserPrincipalName, DisplayName, DeletedDateTime | Format-Table -AutoSize
if ($RestoreId) {
    if ($PSCmdlet.ShouldProcess($RestoreId, 'Restore deleted user')) {
        Restore-MgDirectoryDeletedItem -DirectoryObjectId $RestoreId
        Write-Host "Restored: $RestoreId" -ForegroundColor Green
    }
}
Disconnect-MgGraph | Out-Null
