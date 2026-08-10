<#
.SYNOPSIS
    Convert user mailboxes to shared mailboxes in bulk from a CSV.
.DESCRIPTION
    Reads a CSV of UPNs and converts each UserMailbox to a Shared mailbox, logging
    the result (Converted / Skipped / Failed) to a CSV.
.PARAMETER CsvPath
    CSV containing a 'UserPrincipalName' column.
.PARAMETER OutputPath
    Directory for the result log. Defaults to Downloads.
.NOTES
    Author  : Uzair Ahmad
    Requires: ExchangeOnlineManagement
    Permission: Exchange Administrator
# TAG: content
.EXAMPLE
    .\Convert-UserToSharedMailbox.ps1 -CsvPath .\users.csv
#>
[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory)][ValidateScript({ Test-Path $_ })][string]$CsvPath,
    [string]$OutputPath = (Join-Path $env:USERPROFILE 'Downloads')
)
$ErrorActionPreference = 'Stop'
Import-Module ExchangeOnlineManagement -ErrorAction Stop
Connect-ExchangeOnline -ShowBanner:$false
if (-not (Test-Path $OutputPath)) { New-Item -ItemType Directory -Path $OutputPath -Force | Out-Null }

$log = foreach ($user in Import-Csv $CsvPath) {
    $id = $user.UserPrincipalName
    try {
        $mbx = Get-Mailbox -Identity $id -ErrorAction Stop
        if ($mbx.RecipientTypeDetails -eq 'UserMailbox') {
            if ($PSCmdlet.ShouldProcess($id, 'Convert to shared')) {
                Set-Mailbox -Identity $id -Type Shared -ErrorAction Stop
                Write-Host "Converted: $id" -ForegroundColor Green
                [pscustomobject]@{ User = $id; Status = 'Converted'; Error = '' }
            }
        } else {
            [pscustomobject]@{ User = $id; Status = 'Skipped'; Error = "Not a user mailbox ($($mbx.RecipientTypeDetails))" }
        }
    } catch {
        [pscustomobject]@{ User = $id; Status = 'Failed'; Error = $_.Exception.Message }
    }
}
$out = Join-Path $OutputPath "ConvertToShared_Log_$((Get-Date).ToString('yyyyMMdd_HHmm')).csv"
$log | Export-Csv $out -NoTypeInformation -Encoding UTF8
Write-Host "Log: $out" -ForegroundColor Green
Disconnect-ExchangeOnline -Confirm:$false
