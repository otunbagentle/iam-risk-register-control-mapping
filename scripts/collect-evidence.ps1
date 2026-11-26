<#
.SYNOPSIS
    Collects the audit evidence (E1 to E8) as CSV/TXT files.
.NOTES
    Run on the domain controller. For the "after" run, use -OutputFolder C:\Evidence_After.
    E9 is collected on the workstation:  net localgroup administrators > C:\E9_local_admins.txt
#>
param(
    [string]$OutputFolder = "C:\Evidence"
)

Import-Module ActiveDirectory
$domain = (Get-ADDomain).DistinguishedName
New-Item -ItemType Directory $OutputFolder -Force | Out-Null
$cut = (Get-Date).AddDays(-90)

# E1: enabled accounts never used or inactive for 90+ days
Get-ADUser -Filter 'Enabled -eq $true' -Properties LastLogonDate, Description |
    Where-Object { -not $_.LastLogonDate -or $_.LastLogonDate -lt $cut } |
    Select-Object Name, SamAccountName, LastLogonDate, Description |
    Export-Csv "$OutputFolder\E1_stale_accounts.csv" -NoTypeInformation

# E2: privileged group members
"Domain Admins", "Enterprise Admins", "Schema Admins", "Administrators" | ForEach-Object {
    $g = $_
    Get-ADGroupMember $g -Recursive | Select-Object @{n = 'Group'; e = { $g }}, Name, SamAccountName
} | Export-Csv "$OutputFolder\E2_privileged_members.csv" -NoTypeInformation

# E3: passwords that never expire
Get-ADUser -Filter 'PasswordNeverExpires -eq $true -and Enabled -eq $true' |
    Select-Object Name, SamAccountName |
    Export-Csv "$OutputFolder\E3_pwd_never_expires.csv" -NoTypeInformation

# E4: Kerberoastable accounts (SPN set). krbtgt always has an SPN and is not a finding.
Get-ADUser -Filter 'ServicePrincipalName -like "*"' -Properties ServicePrincipalName, MemberOf |
    Select-Object Name, SamAccountName,
        @{n = 'ServicePrincipalName'; e = { $_.ServicePrincipalName -join ';' }},
        @{n = 'Groups'; e = { $_.MemberOf -join ';' }} |
    Export-Csv "$OutputFolder\E4_kerberoastable.csv" -NoTypeInformation

# E5: password policy
Get-ADDefaultDomainPasswordPolicy | Out-File "$OutputFolder\E5_password_policy.txt"

# E6: Guest account
Get-ADUser Guest | Select-Object Name, Enabled |
    Export-Csv "$OutputFolder\E6_guest.csv" -NoTypeInformation

# E7: privilege creep (users in the most groups)
Get-ADUser -Filter * -Properties MemberOf |
    Select-Object Name, @{n = 'GroupCount'; e = { $_.MemberOf.Count }} |
    Sort-Object GroupCount -Descending | Select-Object -First 10 |
    Export-Csv "$OutputFolder\E7_privilege_creep.csv" -NoTypeInformation

# E8: leavers (accounts in the Disabled Users OU) and whether they are still enabled
Get-ADUser -SearchBase "OU=Disabled Users,$domain" -Filter * -Properties Description |
    Select-Object Name, Enabled, Description |
    Export-Csv "$OutputFolder\E8_leavers_enabled.csv" -NoTypeInformation

Get-ChildItem $OutputFolder
