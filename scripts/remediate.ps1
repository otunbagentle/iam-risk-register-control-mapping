<#
.SYNOPSIS
    Fixes the planted weaknesses (R-001 to R-008). R-009 is a command for the workstation.
.NOTES
    LAB USE ONLY. Run on the domain controller. You are prompted for the password for the
    two new named admin accounts (use 14+ characters). The service account gets a random
    30-character password that is not displayed; store it in a vault if you need it.
#>
param(
    [Parameter(Mandatory)][SecureString]$AdminPassword
)

Import-Module ActiveDirectory
$domainInfo = Get-ADDomain
$domain     = $domainInfo.DistinguishedName
$dnsRoot    = $domainInfo.DNSRoot

# R-001: password and lockout policy
Set-ADDefaultDomainPasswordPolicy -Identity $dnsRoot -ComplexityEnabled $true `
    -MinPasswordLength 12 -PasswordHistoryCount 24 -MaxPasswordAge 90.00:00:00 `
    -LockoutThreshold 5 -LockoutDuration 00:15:00 -LockoutObservationWindow 00:15:00

# R-002 and R-003: named admin accounts, then trim Domain Admins
foreach ($n in @(@("adm.tunde", "Tunde Adeyemi (admin)"), @("adm.zainab", "Zainab Adeyemi (admin)"))) {
    if (-not (Get-ADUser -Filter "SamAccountName -eq '$($n[0])'")) {
        New-ADUser -Name $n[1] -SamAccountName $n[0] -UserPrincipalName "$($n[0])@$dnsRoot" `
            -Path "OU=IT,$domain" -AccountPassword $AdminPassword -Enabled $true
    }
    Add-ADGroupMember "Domain Admins" -Members $n[0]
}
foreach ($u in "admin.shared", "tunde.adeyemi", "fatima.bello", "ngozi.nwosu", "emeka.lawal", "svc-sql") {
    Remove-ADGroupMember "Domain Admins" -Members $u -Confirm:$false -ErrorAction SilentlyContinue
}
Disable-ADAccount admin.shared

# R-004: service account gets a long random password and AES-only Kerberos
Add-Type -AssemblyName System.Web
$svcPw = [System.Web.Security.Membership]::GeneratePassword(30, 5)
Set-ADAccountPassword svc-sql -Reset -NewPassword (ConvertTo-SecureString $svcPw -AsPlainText -Force)
Set-ADUser svc-sql -KerberosEncryptionType AES128, AES256

# R-005: privilege creep
foreach ($g in "GG-Finance", "GG-HR", "GG-IT") {
    Remove-ADGroupMember $g -Members ngozi.nwosu -Confirm:$false -ErrorAction SilentlyContinue
}

# R-006: leavers disabled and stripped of group memberships
foreach ($u in "ade.okafor", "chidi.bello", "amaka.nwosu", "segun.lawal") {
    Disable-ADAccount $u
    Get-ADPrincipalGroupMembership $u | Where-Object { $_.Name -ne "Domain Users" } |
        ForEach-Object { Remove-ADGroupMember $_ -Members $u -Confirm:$false }
    Set-ADUser $u -Description "Leaver - disabled $(Get-Date -Format yyyy-MM-dd) (R-006)"
}

# R-007: passwords that never expire (ordinary users)
foreach ($d in "HR", "Finance", "IT", "Sales", "Legal") {
    Get-ADUser -SearchBase "OU=$d,$domain" -Filter 'PasswordNeverExpires -eq $true' |
        Set-ADUser -PasswordNeverExpires $false
}

# R-008: Guest account
Disable-ADAccount Guest

# R-009: run this on the WORKSTATION as an administrator:
#   net localgroup administrators <DOMAIN>\ngozi.nwosu /delete
# Planned: Windows LAPS and a tiered admin model.
