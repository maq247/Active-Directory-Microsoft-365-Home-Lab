# Phase 3 — OUs, users, groups and joining a client

## Goal
Give Lab Corp a realistic OU/group structure, create users and a separate admin account, join CLIENT01 to the domain, and practise the 5 most common help desk tasks.

## Steps
1. Build the OU structure:
   ```powershell
   $base = "DC=lab,DC=local"
   New-ADOrganizationalUnit -Name "LabCorp" -Path $base
   foreach ($ou in "Users","Computers","Groups","Leavers") {
     New-ADOrganizationalUnit -Name $ou -Path "OU=LabCorp,$base"
   }
   foreach ($dept in "Sales","IT","HR") {
     New-ADOrganizationalUnit -Name $dept -Path "OU=Users,OU=LabCorp,$base"
   }
   ```
2. Create department security groups in OU=Groups.
   _Added by Claude (the guide only names them):_
   ```powershell
   foreach ($g in "GRP-Sales","GRP-IT","GRP-HR","GRP-AllStaff") {
     New-ADGroup -Name $g -GroupScope Global -GroupCategory Security -Path "OU=Groups,OU=LabCorp,DC=lab,DC=local"
   }
   ```
3. Create 2–3 users by hand in **ADUC** (Active Directory Users and Computers) first, to learn the GUI. Bulk creation comes in Phase 5.
   - _Tip (Claude): don't hand-create Ava Singh, Liam Chen, Noah Patel or Emma Brown — those are in `users.csv` and Phase 5 should create them. Use e.g. John Smith (`jsmith`, used in the commands below)._
4. Create a separate admin account `adm.maqdoom` in Domain Admins. **Daily account vs admin account** — use the normal account for everyday logons, the admin one only for admin work.
5. Install Windows 11 on CLIENT01 (NIC on LabNet). Confirm it got a 10.0.0.1xx address:
   ```cmd
   ipconfig /all    # IPv4 10.0.0.1xx, DNS Servers 10.0.0.10
   ```
6. Join the domain (PowerShell as admin on CLIENT01):
   ```powershell
   Add-Computer -DomainName lab.local -NewName CLIENT01 -Credential LAB\Administrator -Restart
   ```
7. On DC01, move CLIENT01 into OU=Computers,OU=LabCorp (by default it lands in the `CN=Computers` container, where GPOs can't be linked):
   ```powershell
   Get-ADComputer CLIENT01 | Move-ADObject -TargetPath "OU=Computers,OU=LabCorp,DC=lab,DC=local"
   ```
   Log in on CLIENT01 as a domain user.
8. Practise the top help desk tasks and screenshot each — reset password, unlock account, force password change at next logon, disable account, add user to group:
   ```powershell
   Unlock-ADAccount -Identity jsmith
   Set-ADAccountPassword -Identity jsmith -Reset -NewPassword (Read-Host -AsSecureString "New pwd")
   Set-ADUser -Identity jsmith -ChangePasswordAtLogon $true
   Search-ADAccount -LockedOut | Select Name, SamAccountName
   # added by Claude, to cover the other two tasks:
   Disable-ADAccount -Identity jsmith
   Add-ADGroupMember -Identity GRP-Sales -Members jsmith
   ```
   These 5 tasks become tickets in Project 2, so write them up well.

## Screenshots
Save to `screenshots/03-users/`:
- [ ] `aduc-ou-tree.png`
- [ ] `client01-ipconfig.png`
- [ ] `client01-joined-lab-local.png` (System → About)
- [ ] `helpdesk-reset-password.png`, `helpdesk-unlock.png`, `helpdesk-force-change.png`, `helpdesk-disable.png`, `helpdesk-add-group.png`

## Verification
```powershell
Get-ADOrganizationalUnit -Filter * | Select Name, DistinguishedName
Get-ADGroup -Filter 'Name -like "GRP-*"'
Get-ADComputer CLIENT01 | Select DistinguishedName   # in OU=Computers,OU=LabCorp
```
On CLIENT01: `whoami` → `lab\<user>`; `nltest /dsgetdc:lab.local` finds DC01.

## Issues and fixes
| Problem | Cause | Fix |
|---|---|---|
| | | |
