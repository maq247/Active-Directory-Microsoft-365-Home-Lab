# Phase 7 — Imaging: Autopilot + Sysprep golden image

## Goal
Deploy Windows 11 the two ways companies do it now: cloud provisioning with Windows Autopilot, and a classic Sysprep golden image. Then compare them.

> Why not MDT/WDS: Microsoft has retired MDT and points users to Autopilot or Configuration Manager. WDS is deprecated and can't run Windows 11 Setup from the stock boot.wim.

## Steps

### 7a. Windows Autopilot (cloud provisioning, recommended)
1. Create a fresh Windows 11 VM **CLIENT02**. VirtualBox gives VMs a blank serial, which Autopilot rejects, so set one **before first boot** (VM powered off), on the host:
   ```powershell
   & "C:\Program Files\Oracle\VirtualBox\VBoxManage.exe" setextradata "CLIENT02" "VBoxInternal/Devices/efi/0/Config/DmiSystemSerial" "LAB-CL02-0001"
   ```
2. At the OOBE screen press **Shift + F10**, run `powershell`, and capture the hardware hash:
   ```powershell
   Set-ExecutionPolicy -Scope Process Bypass -Force
   Install-Script -Name Get-WindowsAutopilotInfo -Force
   Get-WindowsAutopilotInfo -OutputFile C:\AutopilotHWID.csv
   ```
   - _Tip (Claude): if it says `Get-WindowsAutopilotInfo` is not recognised, add the scripts folder to the path first: `$env:Path += ";C:\Program Files\WindowsPowerShell\Scripts"`._
   - `AutopilotHWID.csv` identifies the device — it's in `.gitignore`, don't commit it.
3. Copy the CSV out (USB/shared folder) and upload it: Intune → Devices → Windows → Enrollment → Windows Autopilot → Devices → Import. Wait 5–15 min.
4. Create a dynamic group **AP-Devices** with rule: `(device.devicePhysicalIDs -any (_ -startsWith "[ZTDId]"))`
5. Create an Autopilot deployment profile: User-driven, Microsoft Entra joined, skip privacy/EULA pages, convert all targeted devices = Yes. Assign to AP-Devices.
6. Reset CLIENT02 (Settings → System → Recovery → Reset PC, or reinstall). OOBE shows "Welcome to Lab Corp", the user signs in, and Intune pushes the Phase 6 apps and policies.
7. Screenshot: branded sign-in page, Enrollment Status Page, device listed as compliant.

### 7b. Sysprep golden image (classic on-prem imaging)
1. On a Windows 11 VM, install the "standard build": 7-Zip, Chrome, Adobe Reader, and run updates. Don't sign in with a Microsoft account.
2. Generalize it:
   ```cmd
   C:\Windows\System32\Sysprep\sysprep.exe /generalize /oobe /shutdown
   ```
3. Clone the VM (VirtualBox: right-click → Clone → **Generate new MAC addresses**). Boot the clone: it runs OOBE with your apps already installed. Join it to lab.local (DC01 must be running for this step).
4. Optional: capture the image with DISM from WinPE:
   ```cmd
   dism /Capture-Image /ImageFile:D:\golden.wim /CaptureDir:C:\ /Name:"LabCorp-Win11"
   ```
   (`*.wim` is git-ignored — far too big for GitHub.)

> _16 GB host: shut CLIENT01 down for this phase. Snapshot the golden VM before Sysprep — if Sysprep fails (often because of a Store app update), roll back instead of reinstalling._

### Autopilot vs golden image
| | Autopilot | Sysprep golden image |
|---|---|---|
| Where it runs | Cloud (Intune) | On-prem / hypervisor |
| Time to deploy one device | _fill in_ | _fill in_ |
| Keeping it up to date | _fill in_ | _fill in_ |
| Needs the device in hand? | _fill in_ | _fill in_ |
| Best for | _fill in_ | _fill in_ |

**What I'd pick for a 50-person company and why:** _fill in_

## Screenshots
Save to `screenshots/07-imaging/`:
- [ ] `autopilot-device-imported.png`
- [ ] `autopilot-branded-signin.png`
- [ ] `autopilot-esp.png`
- [ ] `autopilot-device-compliant.png`
- [ ] `sysprep-clone-oobe.png`

## Verification
- Intune → Windows Autopilot devices shows LAB-CL02-0001 with the profile assigned.
- CLIENT02 shows in Intune as compliant with Phase 6 apps installed.
- Sysprep clone boots to OOBE with 7-Zip/Chrome/Reader present and joins lab.local.

## Issues and fixes
| Problem | Cause | Fix |
|---|---|---|
| | | |
