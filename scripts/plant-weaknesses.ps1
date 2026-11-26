<#
.SYNOPSIS
    Plants nine deliberate IAM weaknesses (W1 to W9) for the audit exercise.
.NOTES
    LAB USE ONLY. This weakens the domain on purpose. Never run it on a real environment,
    and keep the lab off the internet while it is weakened.
    Run populate-users.ps1 first. W9 is a command to run on the workstation (see the end).
    You are prompted for the two passwords, so nothing is stored in this file.
#>
param(
    [Parameter(Mandatory)][SecureString]$SharedAdminPassword,
    [Parameter(Mandatory)][SecureString]$ServiceAccountPassword
)

Import-Module ActiveDirectory
$domainInfo = Get-ADDomain
$domain     = $domainInfo.DistinguishedName
$dnsRoot    = $domainInfo.DNSRoot

# W1 (R-001): weak password and lockout policy
Set-ADDefaultDomainPasswordPolicy -Identity $dnsRoot -ComplexityEnabled $false -MinPasswordLength 6 `
    -LockoutThreshold 0 -MaxPasswordAge 0.00:00:00

# W2 (R-002): shared admin account inside Domain Admins
New-ADUser -Name "Admin Shared" -SamAccountName "admin.shared" -Path "OU=IT,$domain" `
    -AccountPassword $SharedAdminPassword -Enabled $true -PasswordNeverExpires $true `
    -Description "Shared IT admin account used by the whole team"
Add-ADGroupMember "Domain Admins" -Members "admin.shared"

# W3 (R-003): too many Domain Admins, including non-IT staff
Add-ADGroupMember "Domain Admins" -Members "tunde.adeyemi", "fatima.bello", "ngozi.nwosu", "emeka.lawal"

# W4 (R-004): over-privileged service account with an SPN (Kerberoastable)
New-ADUser -Name "svc-sql" -SamAccountName "svc-sql" -Path "OU=Service Accounts,$domain" `
    -AccountPassword $ServiceAccountPassword -Enabled $true -PasswordNeverExpires $true `
    -ServicePrincipalNames "MSSQLSvc/fs01.${dnsRoot}:1433"
Add-ADGroupMember "Domain Admins" -Members "svc-sql"

# W5 (R-005): privilege creep (a Sales user keeps access to other departments)
foreach ($g in "GG-Finance", "GG-HR", "GG-IT") { Add-ADGroupMember $g -Members "ngozi.nwosu" }

# W6 (R-006): leavers never disabled, access not removed
foreach ($u in "ade.okafor", "chidi.bello", "amaka.nwosu", "segun.lawal") {
    Set-ADUser $u -Description "LEFT COMPANY 2026-01 - access not removed"
    Move-ADObject -Identity (Get-ADUser $u).DistinguishedName -TargetPath "OU=Disabled Users,$domain"
}

# W7 (R-007): passwords never expire for ordinary users
foreach ($u in "ibrahim.okafor", "zainab.bello", "fatima.okafor") {
    Set-ADUser $u -PasswordNeverExpires $true
}

# W8 (R-008): Guest account enabled
Enable-ADAccount -Identity Guest

# W9 (R-009): local admin sprawl. Run this on the WORKSTATION as an administrator:
#   net localgroup administrators <DOMAIN>\ngozi.nwosu /add
