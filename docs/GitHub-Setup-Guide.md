# GitHub Setup Guide (ps-toolkit)

A step-by-step for publishing this toolkit safely and keeping OneDrive as your working backup. Follow it top to bottom the first time.

## The two-tier system

- **OneDrive `PS-Scripts-Repo/`** — everything: messy WIP, customer-specific scripts, private stuff. Never leaves your machine/tenant.
- **GitHub `ps-toolkit`** — only sanitized, parameterized, documented scripts.

You clone the GitHub repo into a folder inside OneDrive so both sync: Git handles versioning, OneDrive handles backup.

---

## 1. One-time local Git setup

Install Git (`winget install Git.Git`), then set your identity. Use the professional email you want on your GitHub profile so commits attribute correctly.

```powershell
git config --global user.name  "Uzair Ahmad"
git config --global user.email "you@your-professional-domain.com"
git config --global init.defaultBranch main
git config --global commit.gpgsign true   # enable if you set up signing (step 6)
```

---

## 2. Create the repo on GitHub

1. github.com → **New repository**
2. Name: `ps-toolkit`
3. Visibility: **Private** to start (flip to Public only after a final sanitization pass)
4. Do **not** initialize with README/license (this toolkit already has them)
5. Create

---

## 3. Clone into OneDrive

Put the working clone inside OneDrive so it's backed up as you work:

```powershell
$repoRoot = "$env:OneDrive\PS-Scripts-Repo"
New-Item -ItemType Directory -Path $repoRoot -Force | Out-Null
cd $repoRoot
git clone https://github.com/<your-username>/ps-toolkit.git
cd ps-toolkit
```

---

## 4. Drop in the toolkit and verify .gitignore FIRST

Copy the contents of this `ps-toolkit` folder into the clone. **Before your first commit**, confirm `.gitignore` is in place and that no real data is staged:

```powershell
git status
git status --ignored          # confirm *.csv, *.env, *.log, output/ are ignored
```

The included `.gitignore` already blocks `*.csv` (except `sample-*.csv`), `*.env`, `secrets.json`, `*.log`, `output/`, `.vscode/settings.json`, and `/Customers/`. Get this right before the first commit, not after.

---

## 5. Final sanitization pass (do this every time before pushing)

Grep the staged tree for anything that must never ship. Run from the repo root:

```powershell
# Tenant GUIDs
Select-String -Path .\**\*.ps1 -Pattern '[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}'
# Tenant domains
Select-String -Path .\**\*.ps1 -Pattern '\.onmicrosoft\.com'
# Local user paths
Select-String -Path .\**\*.ps1 -Pattern 'C:\\Users\\'
# Plaintext secrets / passwords
Select-String -Path .\**\*.ps1 -Pattern '(?i)(password|secret|clientsecret|apikey)\s*[:=]\s*["'']'
# Pakistani customer domains
Select-String -Path .\**\*.ps1 -Pattern '\.(edu|gov|com)\.pk'
```

Any hit = fix before commit. Nothing should match in this toolkit; the checks are for scripts you add later.

---

## 6. Authentication: PAT (or SSH), not passwords

**Personal Access Token (fine-grained):**
1. GitHub → Settings → Developer settings → **Personal access tokens → Fine-grained**
2. Repository access: only `ps-toolkit`
3. Permissions: **Contents: Read and write**
4. Generate, copy once.
5. Store it in **Windows Credential Manager** (Git will prompt on first push and cache it there). Do not paste it into any script.

**Commit signing (optional but recommended for a public profile):**
- Easiest is SSH-based signing:
```powershell
git config --global gpg.format ssh
git config --global user.signingkey "$env:USERPROFILE\.ssh\id_ed25519.pub"
git config --global commit.gpgsign true
```
- Add the same SSH key to GitHub under **Settings → SSH and GPG keys → New SSH key → Signing Key** so commits show **Verified**.

---

## 7. First commit and push

```powershell
git add .
git commit -m "Initial commit: sanitized M365/Azure admin toolkit"
git branch -M main
git remote -v          # confirm origin points to your repo
git push -u origin main
```

If prompted, authenticate with the PAT; it lands in Credential Manager and won't ask again.

---

## 8. Everyday workflow

```powershell
# after editing or adding a script
git add <path>\<Script>.ps1
git commit -m "Add <Script>: <what it does>"
git push
```

Versioning without Git ceremony is also fine per your rules: `Get-MailboxAudit-v2.ps1` naming works. But once in Git, prefer clean names and let commit history carry versions.

---

## 9. Adding a new script later (checklist)

1. Header block: purpose, author (you), date, required modules, permissions, example.
2. Parameterize everything, no tenant IDs, UPNs, paths, or secrets.
3. Sanitize hard, replace customer names with `<CustomerName>`, tenant IDs with `$TenantId`, paths with `$env:` vars.
4. Tag reusables with `# TAG: content` so you can `grep` them.
5. Run the step-5 sanitization grep.
6. Commit and push.

---

## 10. Flipping to Public

Only after a full step-5 pass on the entire tree:
1. GitHub → repo → **Settings → General → Danger Zone → Change visibility → Public**
2. Remember: **history is forever.** If a secret was ever committed (even in a past private commit), rotate it and consider rewriting history with `git filter-repo` before going public.

---

## Quick reference

| Task | Command |
|---|---|
| See what will be committed | `git status` |
| Confirm ignores work | `git status --ignored` |
| Stage all | `git add .` |
| Commit | `git commit -m "message"` |
| Push | `git push` |
| Pull latest | `git pull` |
| History | `git log --oneline` |
