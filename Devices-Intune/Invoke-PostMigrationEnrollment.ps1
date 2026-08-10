<#
.SYNOPSIS
    Set MDM auto-enroll policy and kick Intune device enrollment.
.DESCRIPTION
    Applies the WorkplaceJoin/MDM auto-enroll registry switches, invokes
    deviceenroller.exe, and confirms the EnterpriseMgmt scheduled tasks are created.
.NOTES
    Author  : Uzair Ahmad
    Requires: Windows, run as Administrator/SYSTEM
    Permission: Local Administrator / SYSTEM
# TAG: content
.EXAMPLE
    .\Invoke-PostMigrationEnrollment.ps1
#>
[CmdletBinding()]
param()
$ErrorActionPreference = 'Stop'
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\CurrentVersion\MDM" /v AutoEnrollMDM       /t REG_DWORD /d 1 /f | Out-Null
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\CurrentVersion\MDM" /v UseAADCredentialType /t REG_DWORD /d 1 /f | Out-Null
$enroller = "$env:windir\system32\deviceenroller.exe"
if (Test-Path $enroller) { & $enroller /c /AutoEnrollMDM; Write-Host "Enrollment kicked." -ForegroundColor Green }
else { Write-Warning "deviceenroller.exe not found." }
Get-ScheduledTask | Where-Object { $_.TaskName -like '*EnterpriseMgmt*' } | Select-Object TaskName, State
