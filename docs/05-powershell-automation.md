# Phase 5 — PowerShell onboarding and offboarding

## Goal
Onboard users in bulk from a CSV and offboard a leaver with one command each, and show how much time that saves over doing it by hand.

## Steps
Scripts: [`scripts/New-LabUsers.ps1`](../scripts/New-LabUsers.ps1), [`scripts/Remove-LabUser.ps1`](../scripts/Remove-LabUser.ps1), [`scripts/users.csv`](../scripts/users.csv).

1. Copy the `scripts/` folder to DC01 (shared folder, or paste into PowerShell ISE / VS Code).
   - _Tip (Claude): if PowerShell says running scripts is disabled, run `Set-ExecutionPolicy -Scope Process Bypass` in that window first. If it says the file is blocked because it was downloaded, run `Unblock-File .\*.ps1`._
2. Dry run, then real run:
   ```powershell
   .\New-LabUsers.ps1 -CsvPath .\users.csv -WhatIf
   .\New-LabUsers.ps1 -CsvPath .\users.csv
   ```
   Screenshot the output table and ADUC showing users in each department OU.
3. Run it again to show the "Skipped - already exists" check works.
4. Offboard:
   ```powershell
   .\Remove-LabUser.ps1 -SamAccountName asingh -WhatIf
   .\Remove-LabUser.ps1 -SamAccountName asingh
   ```
   Screenshot the user in Leavers, disabled.
5. Log in on CLIENT01 as a new user: forced password change + S: drive mapped = proof onboarding works end to end. (Temp password is in `onboarding-log.csv` — that file is git-ignored, don't commit it.)

### Time saved
| Task | By hand | Scripted |
|---|---|---|
| Create 4 users + groups | _~__ min_ | _~__ sec_ |
| Offboard 1 user | _~__ min_ | _~__ sec_ |

### What the scripts do (and what I changed from the guide's version)
_Review notes by Claude. Not yet run against a real DC — verify in your lab and adjust._

**New-LabUsers.ps1**
- **Temp password was thrown away.** The original generated a random password but never recorded it, so nobody could log in as the new user. It's now written to the log (`TempPassword` column). The log is in `.gitignore`.
- **AD errors could slip past `try/catch`.** Added `-ErrorAction Stop` so a failed `New-ADUser` is reported as an error instead of being missed.
- **Group failures were reported as "Error" even though the user had been created.** Groups are now added separately; status says "Created - but group add failed: ..." so you know the account exists.
- **Names with apostrophes/hyphens/spaces** (O'Brien) broke the `-Filter` string and produced invalid usernames. Non-letters are stripped; usernames are capped at 20 characters (AD's pre-Windows 2000 limit).
- **Blank rows/missing columns** now give a clear error instead of a crash.
- Added `-WhatIf` support, `-DisplayName`, a check that the CSV exists, and `#Requires -Modules ActiveDirectory`.
- Known limit: two people with the same first initial + surname (e.g. Ava and Adam Singh) — the second is skipped as "already exists". Fine for the lab; a real script would add a number.

**Remove-LabUser.ps1**
- **Unknown username crashed with a red AD error.** It now says "not found, nothing changed".
- **Running it twice** on the same user would rewrite the description and say "Groups removed: " (empty). It now stops if the user is already in Leavers.
- Added `-ErrorAction Stop` to each change so it stops at the first failure instead of half-finishing silently.
- `-WhatIf` message now lists the groups that would be removed.
- Note: the primary group (Domain Users) can't be removed — AD doesn't allow it, and `MemberOf` doesn't list it, so the script doesn't try.

## Screenshots
Save to `screenshots/05-scripts/`:
- [ ] `onboarding-output.png` (used in README)
- [ ] `onboarding-skipped-rerun.png`
- [ ] `aduc-users-by-department.png`
- [ ] `offboarding-whatif.png`
- [ ] `offboarded-user-in-leavers.png`
- [ ] `new-user-first-login-password-change.png`

## Verification
```powershell
Get-ADUser -Filter * -SearchBase "OU=Users,OU=LabCorp,DC=lab,DC=local" -Properties Department | Select Name, SamAccountName, Department
Get-ADGroupMember GRP-AllStaff | Select SamAccountName
Get-ADUser asingh -Properties Description, Enabled | Select Enabled, Description, DistinguishedName
```

## Issues and fixes
| Problem | Cause | Fix |
|---|---|---|
| | | |
