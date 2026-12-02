# Phase 6 — Microsoft 365, Entra ID, MFA and Intune

## Goal
Stand up a Microsoft 365 Business Premium tenant for Lab Corp: licensed users, MFA enforced with Conditional Access, and a Windows 11 device enrolled and checked for compliance in Intune.

> ⚠️ **Trial:** started on _YYYY-MM-DD_. Calendar reminder set for day 25 (_YYYY-MM-DD_) to cancel. The trial needs a credit card and converts to paid after 30 days. **Don't start it until you reach this phase.**
> Never commit the tenant admin password. Blur the tenant name in screenshots if you like.

## Steps

### 6a. Tenant and users
1. Sign up for the Microsoft 365 Business Premium free trial with a new admin account, e.g. `admin@labcorp<yourname>.onmicrosoft.com`.
2. Admin center (admin.microsoft.com) → Users → Active users → add 3–4 users (same fake names as AD). Assign the Business Premium licence.
3. Create a group `M365-Sales` and add users. Screenshot the licence assignment page.

### 6b. MFA and Conditional Access (entra.microsoft.com)
1. Turn **Security defaults** off (Identity → Overview → Properties), because Conditional Access replaces them.
2. Protection → Conditional Access → New policy **CA01 - Require MFA for all users**: Users = All users (exclude one break-glass admin account), Target resources = All cloud apps, Grant = Require MFA. Start in **Report-only**, then switch to **On**.
   - _Tip (Claude): create the break-glass admin (e.g. `breakglass@...`) with a long lab-only password **before** turning the policy on, and keep its password out of the repo._
3. Log in as a test user, register Microsoft Authenticator, screenshot the MFA prompt.
4. Practise the cloud help desk tasks: reset a user's password, require re-register MFA, revoke sessions, block sign-in.

### 6c. Intune enrollment and compliance (intune.microsoft.com)
1. Devices → Enrollment → Windows → Automatic Enrollment: MDM user scope = **All**.
2. Create a new Windows 11 VM **CLIENT-CLOUD** (not domain joined). During OOBE, or later in Settings → Accounts → Access work or school → Join this device to Microsoft Entra ID, sign in as a test user. It auto-enrolls into Intune.
   - _16 GB host: DC01 isn't needed for this, so shut it down and give CLIENT-CLOUD 4 GB._
3. Devices → Compliance → Create policy (Windows 10 and later) **COMP-Win-Baseline**: require BitLocker, require password (min 8), minimum OS version, firewall on. Assign to All users.
   - _Note (Claude): BitLocker compliance on a VM depends on the virtual TPM being enabled (Phase 1). If it stays non-compliant only on BitLocker, that's a good troubleshooting-log entry._
4. Devices → Configuration → create a profile (e.g. Settings catalog: block Microsoft Store, or set a desktop wallpaper). Assign it.
5. Apps → Windows → add **Microsoft 365 Apps** and **Company Portal**, assign as Required.
6. In Intune, check the device: Compliant / Not compliant. Make it non-compliant on purpose (turn off the firewall), sync, watch it flip, fix it. Screenshot both states.

### Optional stretch: Entra Connect Sync (hybrid identity)
Add the UPN suffix `labcorp<yourname>.onmicrosoft.com` in AD Domains and Trusts, change the users' UPN to it, install Microsoft Entra Connect on DC01, and sync the `LabCorp\Users` OU to the cloud.

## Screenshots
Save to `screenshots/06-intune/`:
- [ ] `m365-licence-assignment.png`
- [ ] `ca01-policy.png`
- [ ] `mfa-prompt.png`
- [ ] `intune-device-enrolled.png`
- [ ] `noncompliant.png` and `compliant.png` (used in README)
- [ ] `apps-assigned.png`

## Verification
- Entra sign-in logs show CA01 applied and MFA satisfied for the test user.
- On CLIENT-CLOUD: `dsregcmd /status` → `AzureAdJoined : YES`.
- Intune → Devices → CLIENT-CLOUD shows Compliant, apps installed.

## Issues and fixes
| Problem | Cause | Fix |
|---|---|---|
| | | |
