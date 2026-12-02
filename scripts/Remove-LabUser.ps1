#Requires -Modules ActiveDirectory
<#
.SYNOPSIS
  Offboards a user: disables, strips groups, records leave date, moves to Leavers OU.

.DESCRIPTION
  1. Disables the account
  2. Removes it from every group it is a member of (except its primary group,
     usually Domain Users, which AD does not let you remove)
  3. Writes "Offboarded <date>. Groups removed: ..." into the Description
     so you can see later what access the person had
  4. Moves the account to OU=Leavers,OU=LabCorp,DC=lab,DC=local

.PARAMETER SamAccountName
  The user's logon name, e.g. asingh

.EXAMPLE
  .\Remove-LabUser.ps1 -SamAccountName asingh -WhatIf
  Shows what would happen without changing anything.

.EXAMPLE
  .\Remove-LabUser.ps1 -SamAccountName asingh
#>
[CmdletBinding(SupportsShouldProcess)]
param(
  [Parameter(Mandatory)][string]$SamAccountName
)

Import-Module ActiveDirectory -ErrorAction Stop
$leavers = "OU=Leavers,OU=LabCorp,DC=lab,DC=local"

try {
  $user = Get-ADUser -Identity $SamAccountName -Properties MemberOf, Description -ErrorAction Stop
} catch {
  Write-Error "User '$SamAccountName' not found in AD. Nothing changed."
  return
}

if ($user.DistinguishedName -like "*,$leavers") {
  Write-Warning "$SamAccountName is already in the Leavers OU. Nothing changed."
  return
}

# Capture group names BEFORE removing anything
$groupDNs = @($user.MemberOf)
$groups   = $groupDNs | ForEach-Object { (Get-ADGroup -Identity $_).Name }
$groupText = if ($groups) { $groups -join ', ' } else { "none" }

if ($PSCmdlet.ShouldProcess($SamAccountName, "Offboard (disable, remove from: $groupText, move to Leavers)")) {
  Disable-ADAccount -Identity $user -ErrorAction Stop

  foreach ($g in $groupDNs) {
    Remove-ADGroupMember -Identity $g -Members $user -Confirm:$false -ErrorAction Stop
  }

  Set-ADUser -Identity $user -Description "Offboarded $(Get-Date -Format yyyy-MM-dd). Groups removed: $groupText" -ErrorAction Stop
  Move-ADObject -Identity $user.DistinguishedName -TargetPath $leavers -ErrorAction Stop

  Write-Output "Offboarded $SamAccountName. Removed from: $groupText"
}
