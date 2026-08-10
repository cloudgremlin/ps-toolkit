<#
.SYNOPSIS
    Audit a Windows build/media folder for customization artifacts and keyword hits.
.DESCRIPTION
    Recursively scans a folder for known customization files (unattend.xml,
    setupcomplete.cmd, scripts, registry files, provisioning packages, etc.) and
    searches their contents for identity/tenant/domain keywords. Produces CSV + JSON.
.PARAMETER Path
    Root folder to scan (e.g. an extracted Windows image or build share).
.PARAMETER Keywords
    Keyword/regex list to search for. A sensible default set is used if omitted.
.PARAMETER OutputDir
    Directory for the reports. Defaults to a timestamped folder under the script path.
.NOTES
    Author  : Uzair Ahmad
    Requires: PowerShell 5.1+ (DISM optional for image mounts)
    Permission: Local Administrator (for image mounts)
# TAG: content
.EXAMPLE
    .\Scan-WindowsSetup.ps1 -Path 'E:\WinBuild'
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory)][ValidateScript({ Test-Path $_ -PathType Container })][string]$Path,
    [string[]]$Keywords = @('TenantId','AzureAD','Entra','Autopilot','DomainJoin','UPN','SCP','Federation','FirstLogonCommands'),
    [string]$OutputDir
)
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest

if (-not $OutputDir) {
    $OutputDir = Join-Path (Split-Path -Parent $PSCommandPath) ("Audit_" + (Get-Date -Format 'yyyyMMdd_HHmmss'))
}
New-Item -ItemType Directory -Path $OutputDir -Force | Out-Null

$targets = Get-ChildItem -Path $Path -Recurse -File -ErrorAction SilentlyContinue -Include `
    *.xml,*.ps1,*.cmd,*.bat,*.vbs,*.reg,*.json,*.ini,*.cfg,*.inf,*.ppkg | Sort-Object FullName -Unique

$results = New-Object System.Collections.Generic.List[object]
foreach ($f in $targets) {
    $hits = @()
    try {
        $lines = Get-Content -LiteralPath $f.FullName -ErrorAction Stop
        for ($i = 0; $i -lt $lines.Count; $i++) {
            foreach ($p in $Keywords) {
                if ($lines[$i] -match $p) {
                    $hits += [pscustomobject]@{ Line = $i + 1; Pattern = $p; Text = $lines[$i].Trim() }
                }
            }
        }
    } catch { }
    $results.Add([pscustomobject]@{
        FilePath  = $f.FullName
        Extension = $f.Extension
        SizeBytes = $f.Length
        SHA256    = (Get-FileHash -Algorithm SHA256 -Path $f.FullName -ErrorAction SilentlyContinue).Hash
        HitCount  = $hits.Count
        Hits      = $hits
    })
}

$csv  = Join-Path $OutputDir 'WinSetup_Audit.csv'
$json = Join-Path $OutputDir 'WinSetup_Audit.json'
$results | Select-Object FilePath, Extension, SizeBytes, SHA256, HitCount,
    @{ n='HitPatterns'; e = { ($_.Hits.Pattern | Sort-Object -Unique) -join '; ' } } |
    Export-Csv -Path $csv -NoTypeInformation -Encoding UTF8
$results | ConvertTo-Json -Depth 6 | Out-File -FilePath $json -Encoding UTF8

Write-Host "Scan complete." -ForegroundColor Cyan
Write-Host " CSV : $csv"
Write-Host " JSON: $json"
$results | Where-Object HitCount -gt 0 | Sort-Object HitCount -Descending |
    Select-Object -First 25 FilePath, HitCount | Format-Table -AutoSize
