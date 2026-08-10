<#
.SYNOPSIS
    Create transport rules to block IPs, URLs, or attachment file types.
.DESCRIPTION
    Creates a mail-flow (transport) rule to reject messages from specified sender IP
    ranges, containing specified URLs, or carrying specified attachment extensions.
.PARAMETER RuleType
    'IP', 'URL', or 'FileType'.
.PARAMETER Values
    Values to match (IP ranges, URL substrings, or extensions like 'exe','js').
.PARAMETER RuleName
    Name for the transport rule.
.NOTES
    Author  : Uzair Ahmad
    Requires: ExchangeOnlineManagement
    Permission: Exchange Administrator
# TAG: content
.EXAMPLE
    .\New-MailFlowBlockRule.ps1 -RuleType FileType -Values 'exe','js','vbs' -RuleName 'Block-RiskyAttachments'
#>
[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory)][ValidateSet('IP','URL','FileType')][string]$RuleType,
    [Parameter(Mandatory)][string[]]$Values,
    [Parameter(Mandatory)][string]$RuleName
)
$ErrorActionPreference = 'Stop'
Import-Module ExchangeOnlineManagement -ErrorAction Stop
Connect-ExchangeOnline -ShowBanner:$false
if ($PSCmdlet.ShouldProcess($RuleName, "Create $RuleType block rule")) {
    switch ($RuleType) {
        'IP'       { New-TransportRule -Name $RuleName -SenderIpRanges $Values -RejectMessageReasonText 'Blocked by policy' }
        'URL'      { New-TransportRule -Name $RuleName -SubjectOrBodyContainsWords $Values -RejectMessageReasonText 'Blocked URL' }
        'FileType' { New-TransportRule -Name $RuleName -AttachmentExtensionMatchesWords $Values -RejectMessageReasonText 'Blocked attachment type' }
    }
    Write-Host "Created rule '$RuleName' ($RuleType)." -ForegroundColor Green
}
Disconnect-ExchangeOnline -Confirm:$false
