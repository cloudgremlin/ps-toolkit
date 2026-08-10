# Script Folder Audit & Sanitization Summary

Full review of the OneDrive `Scripts` folder: **257 files** (217 `.ps1`, 33 `.txt`, 3 `.docx`, 2 `.jpg`, 1 `.psm1`, 1 `.pdf`), reviewed in 13 batches.

## Approach

The goal was to get **the whole body of work publishable**, not to hide anything. So every distinct capability was:

1. **Deduplicated** — exact and near-duplicate copies collapsed to one.
2. **Consolidated** — families of near-identical scripts (14 licensing variants, 5 domain-change variants, etc.) merged into single parameterized tools.
3. **Sanitized** — customer names, tenant IDs, UPNs, real paths, and secrets replaced with parameters and generic placeholders (`contoso.com`, `<tenant-id>`, `$env:` vars).
4. **Standardized** — every script got a header block, `param()`/`[CmdletBinding()]`, and a `# TAG: content` marker.

## Result

**59 clean, generic scripts** across 11 categories, representing every technique in the original folder. Nothing withheld, just cleaned. Validation confirms zero tenant GUIDs, zero real `.onmicrosoft.com` tenants, zero `C:\Users\<name>` paths, zero `.pk` domains, and zero plaintext secrets across all 59 files.

## What each original mapped to

| Original family (count) | Consolidated into |
|---|---|
| Licensing: SwapLicenses, AssignLicense x4, DisableEXO, ChangeLicensesWithDisabledPlan, MSGraph, BStoE5, script.ps1 (~14) | `Licensing/Set-BulkLicense.ps1` (+ report, unlicensed, usage-location) |
| ChangeDomain x5, ChangeUPN x3 | `Users/Update-UserPrincipalName.ps1` |
| BlockSignIn x4 | `Users/Block-UserSignIn.ps1` + `Revoke-UserSessions.ps1` |
| CreateBulkUsers x5 | `Users/New-BulkUsers.ps1` |
| RemoveAlias x5 | `Mailboxes/Remove-EmailAlias.ps1` |
| ProfileCleanup x6 | `Devices-Intune/Reset-M365Profile.ps1` (flagship) |
| Get-Teams x4, teams_creation | `Teams/Get-TeamsReport.ps1` + `New-Teams.ps1` |
| DL/Group export-import (~9) | `Groups-and-DLs/*` (export, import, membership, permissions) |
| Mailbox stats/size (~5) | `Mailboxes/Get-MailboxStatisticsReport.ps1` |
| ShellOnboarding x3, HybridJoin | `Devices-Intune/Set-HybridJoinTenant.ps1` |
| IntuneOnboarding x3, PostMigration x3 | `Devices-Intune/Invoke-PostMigrationEnrollment.ps1` |
| hardmatch x3 / Recover-Deleted | `Migration/Set-ImmutableIdMapping.ps1` |
| Block domains/senders/IPs/URLs/filetypes | `Security-Compliance/Set-Blocked*.ps1`, `New-MailFlowBlockRule.ps1` |
| Partner Center exports, GDAP | `Partner-Center/*` |

## Confirmed duplicate sets (collapsed)

IntuneOnboardingAutomated x3 · PostMigration x3 · ProfileCleanup x3 · ShellOnboarding x3 · GetMailboxStats x2 · Get-MailboxFolderStatistics x2 · meeting_rooms x2 · Recover Deleted Account = hardmatch.

## 🚨 Security actions (independent of publishing)

Two **live application secrets** were found in the originals. **Rotate both in Entra ID**, regardless of GitHub:

1. `TenantToTenant.ps1` — client secret `dQP8QOW_ER8…` (App `191b5155-…`).
2. `New-MailUsers.ps1` — secret `177a3693-…` (App `0f5b747c-…`).

Also: `Device Name.txt` held a real BitLocker recovery key (move to a vault, delete from the folder); several files hardcoded the password `DsDggfde4563!` and `Create-LocalAdmin.ps1` used `Admin@123` — rotate if ever real.

## Third-party code (kept out of the repo; attribute if reused)

- `CreateMsTeamsComprehensive.psm1` — JIJI Technologies (signed module).
- `Remove Mail Items.ps1` — Michel de Rooij's `Remove-DuplicateItems.ps1`.
- `BulkAddToDistributionGroup.ps1` — ThatLazyAdmin.
- `IntuneBackupAndRestore.ps1` — community module wrapper.
- `teams_creation.ps1` — jorgebernhardt.com reference.

## Documentation assets (clean, worth publishing separately)

- `Microsoft API Setup & Validation Guide.pdf` — Graph + Azure cost API how-to (placeholders only).
- `SuccessFactors Sync with AD.docx` — Entra provisioning guide (generic).

These are good `docs/` or blog material; add sanitized copies if you want them in the repo.
