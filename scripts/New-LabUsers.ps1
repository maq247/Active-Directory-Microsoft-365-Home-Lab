#Requires -Modules ActiveDirectory
<#
.SYNOPSIS
  Bulk-onboards users from a CSV into lab.local.

.DESCRIPTION
  For each row in the CSV (FirstName, LastName, Department, Title) the script:
    - builds a username: first initial + last name, lower case (Ava Singh -> asingh)
    - skips the user if that username already exists
    - creates the account in OU=<Department>,OU=Users,OU=LabCorp,DC=lab,DC=local
    - sets a random temporary password and forces a change at first logon
    - adds the user to GRP-<Department> and GRP-AllStaff
  Results (including each temporary password, so help desk can hand it over)
  are written to a log CSV. The log is in .gitignore: never commit it.

.PARAMETER CsvPath
  Path to the users CSV.

.PARAMETER LogPath
  Where to write the results log. Default: .\onboarding-log.csv

.EXAMPLE
  .\New-LabUsers.ps1 -CsvPath .\users.csv

.EXAMPLE
  .\New-LabUsers.ps1 -CsvPath .\users.csv -WhatIf
  Shows what would be created without changing AD.

.NOTES
  Lab-only. Temporary passwords look like Welcome-4821! (13 chars, upper/lower/
  digit/symbol) so they pass the Phase 4 policy of minimum length 12.
#>
[CmdletBinding(SupportsShouldProcess)]
param(
  [Parameter(Mandatory)]
  [ValidateScript({ Test-Path $_ -PathType Leaf })]
  [string]$CsvPath,

  [string]$LogPath = ".\onboarding-log.csv"
)

Import-Module ActiveDirectory -ErrorAction Stop

$domain  = "lab.local"
$base    = "OU=Users,OU=LabCorp,DC=lab,DC=local"
$results = [System.Collections.Generic.List[object]]::new()

foreach ($u in Import-Csv $CsvPath) {
  $first = "$($u.FirstName)".Trim()
  $last  = "$($u.LastName)".Trim()
  $dept  = "$($u.Department)".Trim()
  $title = "$($u.Title)".Trim()

  if (-not $first -or -not $last -or -not $dept) {
    $results.Add([pscustomobject]@{User="(row: $first $last)"; Department=$dept; Status="Error: FirstName, LastName and Department are required"; TempPassword=""})
    continue
  }

  # Letters only (O'Brien -> obrien, Smith-Jones -> smithjones), max 20 chars (pre-Windows 2000 logon name limit)
  $sam = (($first.Substring(0,1) + $last) -replace '[^a-zA-Z]', '').ToLower()
  if ($sam.Length -gt 20) { $sam = $sam.Substring(0,20) }

  if (Get-ADUser -Filter "SamAccountName -eq '$sam'") {
    $results.Add([pscustomobject]@{User=$sam; Department=$dept; Status="Skipped - already exists"; TempPassword=""})
    continue
  }

  $ouPath = "OU=$dept,$base"
  $plainPwd = "Welcome-" + (Get-Random -Minimum 1000 -Maximum 10000) + "!"
  $tempPwd  = ConvertTo-SecureString $plainPwd -AsPlainText -Force

  if (-not $PSCmdlet.ShouldProcess("$sam in $ouPath", "Create user")) {
    $results.Add([pscustomobject]@{User=$sam; Department=$dept; Status="WhatIf - would create"; TempPassword=""})
    continue
  }

  try {
    New-ADUser -Name "$first $last" -DisplayName "$first $last" -GivenName $first -Surname $last `
      -SamAccountName $sam -UserPrincipalName "$sam@$domain" -Department $dept -Title $title `
      -Path $ouPath -AccountPassword $tempPwd -ChangePasswordAtLogon $true -Enabled $true `
      -ErrorAction Stop
  } catch {
    $results.Add([pscustomobject]@{User=$sam; Department=$dept; Status="Error creating user: $($_.Exception.Message)"; TempPassword=""})
    continue
  }

  # Groups handled separately so a missing group doesn't hide the fact the account was created
  $groupErrors = @()
  foreach ($g in "GRP-$dept", "GRP-AllStaff") {
    try   { Add-ADGroupMember -Identity $g -Members $sam -ErrorAction Stop }
    catch { $groupErrors += "$g ($($_.Exception.Message))" }
  }

  $status = if ($groupErrors) { "Created - but group add failed: $($groupErrors -join '; ')" } else { "Created" }
  $results.Add([pscustomobject]@{User=$sam; Department=$dept; Status=$status; TempPassword=$plainPwd})
}

$results | Export-Csv $LogPath -NoTypeInformation -WhatIf:$false   # always write the log, even in -WhatIf mode
$results | Format-Table -AutoSize
Write-Host "Log written to $LogPath (contains temporary passwords - do not commit)." -ForegroundColor Yellow
