# Phase 2 — Build the domain controller

## Goal
Turn DC01 into the domain controller for `lab.local`, with DNS (forwarding to the internet) and DHCP for the LabNet network.

## Steps
All commands in PowerShell **as Administrator** on DC01.

1. Rename and set a static IP:
   ```powershell
   Rename-Computer -NewName DC01 -Restart
   # after reboot:
   Get-NetAdapter   # note the InterfaceAlias, usually "Ethernet"
   New-NetIPAddress -InterfaceAlias "Ethernet" -IPAddress 10.0.0.10 -PrefixLength 24 -DefaultGateway 10.0.0.1
   Set-DnsClientServerAddress -InterfaceAlias "Ethernet" -ServerAddresses 127.0.0.1
   ```
2. Install AD DS and promote to a new forest:
   ```powershell
   Install-WindowsFeature AD-Domain-Services -IncludeManagementTools
   Install-ADDSForest -DomainName "lab.local" -DomainNetbiosName "LAB" -InstallDns -Force
   # set a DSRM password when prompted (lab-only password); server reboots
   ```
3. Add a DNS forwarder so the lab reaches the internet:
   ```powershell
   Add-DnsServerForwarder -IPAddress 8.8.8.8, 1.1.1.1
   ```
4. Install and authorize DHCP:
   ```powershell
   Install-WindowsFeature DHCP -IncludeManagementTools
   Add-DhcpServerInDC -DnsName DC01.lab.local -IPAddress 10.0.0.10
   Add-DhcpServerv4Scope -Name "LabNet" -StartRange 10.0.0.100 -EndRange 10.0.0.200 -SubnetMask 255.255.255.0
   Set-DhcpServerv4OptionValue -ScopeId 10.0.0.0 -Router 10.0.0.1 -DnsServer 10.0.0.10 -DnsDomain lab.local
   ```
   _Added by Claude: Server Manager keeps a yellow "Complete DHCP configuration" flag after a PowerShell install. These clear it:_
   ```powershell
   Add-DhcpServerSecurityGroup
   Set-ItemProperty -Path HKLM:\SOFTWARE\Microsoft\ServerManager\Roles\12 -Name ConfigurationState -Value 2
   Restart-Service DHCPServer
   ```
5. Verify (screenshot each) — see Verification below.
6. Snapshot: `DC01 - domain built`.

## Screenshots
Save to `screenshots/02-dc/`:
- [ ] `get-addomain.png`
- [ ] `nslookup-lab-local.png`
- [ ] `server-manager-roles-green.png` — AD DS / DNS / DHCP healthy
- [ ] `dhcp-scope.png` — DHCP console with the LabNet scope

## Verification
```powershell
Get-ADDomain                 # shows lab.local, NetBIOS LAB
nslookup lab.local           # answers 10.0.0.10
Resolve-DnsName microsoft.com   # proves the forwarder works
Get-DhcpServerv4Scope        # LabNet scope active
Get-DhcpServerInDC           # DC01 authorized
```

**Interview talking point:** why the DC points DNS at itself, and why AD depends on DNS (clients find the DC through SRV records, e.g. `_ldap._tcp.dc._msdcs.lab.local`).

## Issues and fixes
| Problem | Cause | Fix |
|---|---|---|
| | | |
