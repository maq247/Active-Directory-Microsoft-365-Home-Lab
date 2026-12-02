# Phase 4 — Group Policy

## Goal
Create, link and prove 5 Group Policies (password/lockout, mapped drives, USB block, desktop lockdown, wallpaper), then break one on purpose and fix it.

## Steps
Open **Group Policy Management** (`gpmc.msc`) on DC01.

| GPO name | Link to | Setting path | What to set |
|---|---|---|---|
| Default Domain Policy (edit) | Domain | Computer Config → Policies → Windows Settings → Security Settings → Account Policies | Min length 12, history 10, lockout after 5 attempts for 15 min |
| GPO-MapDrives | OU=Users | User Config → Preferences → Windows Settings → Drive Maps | S: → `\\DC01\Shared`; H: → `\\DC01\Home$\%USERNAME%` |
| GPO-BlockUSBStorage | OU=Computers | Computer Config → Policies → Admin Templates → System → Removable Storage Access | All Removable Storage classes: Deny all access = Enabled |
| GPO-DesktopLockdown | OU=Sales | User Config → Policies → Admin Templates → Control Panel | Prohibit access to Control Panel and PC settings = Enabled |
| GPO-Wallpaper | OU=Users | User Config → Admin Templates → Desktop → Desktop | Desktop Wallpaper = `\\DC01\Shared\wallpaper.jpg` |

_"OU=Users" means `OU=Users,OU=LabCorp`, not the built-in `CN=Users` container (you can't link GPOs to containers)._

1. Create the shares first:
   ```powershell
   New-Item C:\Shares\Shared -ItemType Directory
   New-SmbShare -Name Shared -Path C:\Shares\Shared -FullAccess "LAB\GRP-AllStaff"
   ```
   _Added by Claude: the guide maps H: to `\\DC01\Home$` but never creates it. Suggested version (my guess at a sensible setup):_
   ```powershell
   New-Item C:\Shares\Home -ItemType Directory
   New-SmbShare -Name 'Home$' -Path C:\Shares\Home -FullAccess "LAB\GRP-AllStaff"
   # one folder per user, only that user (and admins) can open it
   foreach ($u in Get-ADUser -SearchBase "OU=Users,OU=LabCorp,DC=lab,DC=local" -Filter *) {
     $p = "C:\Shares\Home\$($u.SamAccountName)"
     New-Item $p -ItemType Directory -Force | Out-Null
     icacls $p /inheritance:r /grant "LAB\$($u.SamAccountName):(OI)(CI)M" "Administrators:(OI)(CI)F" "SYSTEM:(OI)(CI)F" | Out-Null
   }
   ```
   Re-run the `foreach` after Phase 5 creates new users. Copy a `wallpaper.jpg` into `C:\Shares\Shared`.
2. Create and link each GPO in the table.
3. On CLIENT01: `gpupdate /force`, log off/on, then prove each one works (S: drive appears, Control Panel blocked for a Sales user, lockout after 5 bad passwords).
4. Run `gpresult /h C:\gpo-report.html` and screenshot the report.
5. **Deliberately break one:** link a GPO to the wrong OU, see it fail, fix it. Write it up in `troubleshooting-log.md` — the best interview story you'll have.

Export as evidence and commit a copy to `docs/`:
```powershell
Get-GPOReport -All -ReportType Html -Path C:\GPOReport.html
```

## Screenshots
Save to `screenshots/04-gpo/`:
- [ ] `gpmc-linked-gpos.png`
- [ ] `gpo-s-drive-mapped.png`
- [ ] `gpo-usb-blocked.png`
- [ ] `gpo-control-panel-blocked.png`
- [ ] `gpo-account-lockout.png`
- [ ] `gpresult-report.png`

## Verification
```cmd
gpresult /r          :: "Applied Group Policy Objects" lists each GPO
net use              :: S: and H: mapped
```
```powershell
Get-ADUser jsmith -Properties LockedOut | Select LockedOut   # True after 5 bad passwords
```

## Issues and fixes
| Problem | Cause | Fix |
|---|---|---|
| _e.g. GPO-DesktopLockdown didn't apply_ | _linked to OU=Computers (it's a User Config setting)_ | _re-linked to OU=Sales, gpupdate /force, logged off/on_ |
