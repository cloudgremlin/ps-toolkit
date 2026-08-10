# ps-toolkit

A comprehensive, sanitized library of PowerShell scripts for Microsoft 365 and Azure administration, built from years of real migration and admin work and cleaned for public use.

Every script is **parameterized and free of tenant IDs, UPNs, secrets, and customer names**. Supply your own values via parameters or CSV inputs (never committed, see `.gitignore`). Placeholders like `<tenant-id>`, `contoso.com`, and `$env:` variables mark where your values go.

## Coverage

**59 scripts across 11 areas** covering the full lifecycle: identity, licensing, mail, collaboration, devices, migration, and governance.

| Folder | Scripts | What it covers |
|---|---:|---|
| `Users/` | 10 | Bulk create/delete, UPN changes, password reset, block sign-in, revoke sessions, attribute/manager updates, MFA registration report, restore deleted, sign-in report |
| `Mailboxes/` | 13 | Stats, convert to shared, forwarding, delegation, permissions report, archive enable, auditing, ExchangeGuid stamping, alias removal, SMTP/GAL, shared mailbox, contacts, mail users |
| `Groups-and-DLs/` | 7 | Export/import DLs, add members, create DLs, DL permissions, group membership export, primary SMTP change |
| `Licensing/` | 4 | Bulk assign/swap/disable-plan, license report, unlicensed users, usage location |
| `Teams/` | 2 | Teams inventory report, bulk team creation |
| `SharePoint-OneDrive/` | 4 | OneDrive usage, URL resolver, admin-access grant, site permissions export |
| `Devices-Intune/` | 5 | Hybrid-join re-point, post-migration enrollment, policy export, Windows setup scanner, M365 profile reset |
| `Security-Compliance/` | 7 | Blocked domains/senders, mail-flow block rules, audit-log search, litigation hold, self-service purchase, external file sharing |
| `Reporting/` | 3 | Forwarding report, M365 usage report, room mailbox report |
| `Partner-Center/` | 2 | CSP customer subscriptions, GDAP relationships |
| `Migration/` | 2 | ImmutableId hard-match, proxy addresses |

## Requirements

Install only what a given script needs (each header lists its modules):

```powershell
Install-Module Microsoft.Graph -Scope CurrentUser
Install-Module ExchangeOnlineManagement -Scope CurrentUser
Install-Module MicrosoftTeams -Scope CurrentUser
Install-Module Microsoft.Online.SharePoint.PowerShell -Scope CurrentUser
Install-Module PartnerCenter -Scope CurrentUser        # Partner-Center scripts
Install-Module MSCommerce -Scope CurrentUser            # self-service purchase
```

PowerShell 7+ recommended. Run with the least privilege noted in each header.

## Usage

Every script is self-documenting:

```powershell
Get-Help .\Licensing\Set-BulkLicense.ps1 -Full
```

Example:

```powershell
.\Licensing\Set-BulkLicense.ps1 -CsvPath .\my-users.csv -AddSkuPartNumber 'SPE_E3' -UsageLocation 'US'
```

Most bulk scripts take a CSV with a `UserPrincipalName` column and support `-WhatIf`. See `sample-users.csv` for the shape.

## Conventions

- **Header block** on every script: purpose, author, required modules, permissions, example.
- **`# TAG: content`** on every reusable/article-worthy script (all of them here).
- **`[CmdletBinding()]` + `param()`** on every script; destructive ones support `-WhatIf`.
- **No hardcoded secrets or customer data.** Secrets are read via `Read-Host -AsSecureString`, `Get-Credential`, or `$env:` variables.

## Security

Never commit real CSVs, logs, or output. The bundled `.gitignore` blocks `*.csv` (except `sample-*.csv`), `*.env`, `secrets.json`, `*.log`, `output/`, and `/Customers/`. If a secret is ever committed, rotate it, history is forever.

## Docs

- [`docs/GitHub-Setup-Guide.md`](docs/GitHub-Setup-Guide.md) — publish and maintain this repo (two-tier OneDrive + Git, PAT auth, signing, sanitization checks).
- [`docs/AUDIT-SUMMARY.md`](docs/AUDIT-SUMMARY.md) — how the source folder was audited, deduplicated, and sanitized.

## License

MIT, see [LICENSE](LICENSE).
