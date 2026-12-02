# Phase 1 — Hypervisor, downloads and VMs

## Goal
Build the virtual hardware for Lab Corp: a VirtualBox NAT Network called `LabNet` (10.0.0.0/24) and the DC01 VM with a clean, updated, activated Windows Server 2025 install.

## Steps

### Host PC
| Item | My PC |
|---|---|
| RAM | 16 GB |
| Free SSD space | _fill in_ GB |
| CPU | _fill in_ (VT-x / AMD-V enabled: yes/no) |
| Windows edition | Windows Home (so VirtualBox, not Hyper-V) |
| Hypervisor | VirtualBox _7.x.x_ |

### Running this lab on 16 GB RAM
> _Added by Claude, not in the original guide. These numbers are suggestions, adjust after watching Task Manager._

- **Never run more than DC01 + one client at the same time.** DC01 + CLIENT01 in Phases 3–5, DC01 + CLIENT02 (or CLIENT-CLOUD) in Phases 6–7. Shut the other client down, don't just pause it.
- Suggested RAM: **DC01 = 3 GB**, **each Windows 11 client = 4 GB**. That's 7 GB for the VMs and ~9 GB left for the host. (The guide's 4 GB for DC01 works too, but leaves the host tight once a client is running.)
- Phase 6 `CLIENT-CLOUD` is not domain joined, so **DC01 can be off** while you work on it. Phase 7 Autopilot (7a) also doesn't need DC01. The Sysprep clone (7b) does, because it joins lab.local at the end.
- Keep **2 vCPUs per VM**, and don't give VMs more than half your host's cores in total.
- Before starting VMs: close Chrome tabs, Teams, games and other heavy apps. Keep Task Manager → Performance open the first evening and watch memory stay under ~90%.
- Use **ACPI Shutdown** (or shut down inside Windows), not "Power off", so Windows doesn't need to repair itself next boot.
- Windows Update inside the VMs is the biggest slowdown. Let it finish once, snapshot, then pause updates for a week in each VM.
- If the host still struggles: drop the client to 3 GB during setup steps that don't need much (it will be slow but work), or run DC01 alone for Phase 2.

### Hypervisor and ISOs
1. Enable virtualization in BIOS (Intel VT-x or AMD SVM).
2. Install VirtualBox 7.x + the Extension Pack (same version number as VirtualBox). Hyper-V is not available on Windows Home, so this lab uses VirtualBox throughout.
   - _Tip (Claude): if VMs are very slow or show a green turtle icon in the status bar, Windows is holding the virtualization hardware. On Windows Home check Windows Security → Device security → Core isolation → **Memory integrity**: turning it off (and rebooting) usually fixes it. Write it up in the troubleshooting log if it happens._
3. From the Microsoft Evaluation Center download the Windows Server 2025 ISO and the Windows 11 Enterprise evaluation ISO. Store them **outside** the repo folder.
4. Create the NAT Network: File → Tools → Network Manager → NAT Networks → Create
   - Name: `LabNet`
   - IPv4 prefix: `10.0.0.0/24`
   - DHCP: **unticked** (DC01 will do DHCP)

### VMs
| VM | OS | RAM (16 GB host) | CPU | Disk | IP |
|---|---|---|---|---|---|
| DC01 | Windows Server 2025 Standard (Desktop Experience) | 3 GB | 2 | 60 GB | 10.0.0.10 (static) |
| CLIENT01 | Windows 11 Enterprise | 4 GB | 2 | 64 GB | DHCP from DC01 |
| CLIENT02 | Windows 11 Enterprise | 4 GB | 2 | 64 GB | DHCP from DC01 (create in Phase 7 via imaging) |

5. Create DC01 with the table above, NIC attached to **NAT Network → LabNet**.
6. For Windows 11 VMs: enable EFI, Secure Boot and TPM 2.0 in VM settings, or Windows 11 setup refuses to install.
7. Install Windows Server on DC01 → **Standard Evaluation (Desktop Experience)**. Install Guest Additions. Run Windows Update. Activate online (within 10 days).
8. Snapshot: `DC01 - clean install`.

## Screenshots
Save to `screenshots/01-lab/`:
- [ ] `virtualbox-natnetwork-labnet.png` — LabNet settings (10.0.0.0/24, DHCP off)
- [ ] `dc01-vm-settings.png` — DC01 RAM/CPU/disk/network
- [ ] `dc01-winver.png` — Windows Server 2025 installed
- [ ] `dc01-snapshot.png` — snapshot list

Network diagram: draw in draw.io (LabNet box, DC01 10.0.0.10, CLIENT01/02 on DHCP, gateway 10.0.0.1 out to the internet) → export to `diagrams/network-diagram.png`.

## Verification
- `winver` on DC01 shows Windows Server 2025.
- `slmgr /xpr` (or Settings → Activation) shows activated / evaluation days left.
- VirtualBox shows the snapshot `DC01 - clean install`.

## Issues and fixes
| Problem | Cause | Fix |
|---|---|---|
| _e.g. VirtualBox "VT-x is not available"_ | _virtualization off in BIOS, or Hyper-V/Memory Integrity holding it_ | _what you did_ |
