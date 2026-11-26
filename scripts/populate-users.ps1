<#
.SYNOPSIS
    Builds the GlobalCorp lab directory: OUs, department groups and 50 users.
.NOTES
    LAB USE ONLY. Run in an elevated PowerShell on the domain controller.
    You are prompted for the initial password, so nothing is stored in this file.
#>
param(
    [Parameter(Mandatory)]
    [SecureString]$InitialPassword
)

Import-Module ActiveDirectory
$domainInfo = Get-ADDomain
$domain     = $domainInfo.DistinguishedName

$departments = "HR", "Finance", "IT", "Sales", "Legal"
$extraOUs    = "Service Accounts", "Disabled Users"

# Organisational units
foreach ($ou in ($departments + $extraOUs)) {
    if (-not (Get-ADOrganizationalUnit -Filter "Name -eq '$ou'")) {
        New-ADOrganizationalUnit -Name $ou -Path $domain -ProtectedFromAccidentalDeletion $false
    }
}

# One global security group per department
foreach ($d in $departments) {
    if (-not (Get-ADGroup -Filter "Name -eq 'GG-$d'")) {
        New-ADGroup -Name "GG-$d" -GroupScope Global -GroupCategory Security -Path "OU=$d,$domain"
    }
}

# Ten users per department (50 in total); one surname per department, in the order above
$firstNames = "Ade", "Chidi", "Fatima", "Tunde", "Ngozi", "Ibrahim", "Amaka", "Segun", "Zainab", "Emeka"
$lastNames  = "Okafor", "Bello", "Adeyemi", "Nwosu", "Lawal"

for ($i = 0; $i -lt $departments.Count; $i++) {
    foreach ($first in $firstNames) {
        $last = $lastNames[$i]
        $sam  = "$($first.ToLower()).$($last.ToLower())"
        if (-not (Get-ADUser -Filter "SamAccountName -eq '$sam'")) {
            New-ADUser -Name "$first $last" -GivenName $first -Surname $last -SamAccountName $sam `
                -UserPrincipalName "$sam@$($domainInfo.DNSRoot)" -Path "OU=$($departments[$i]),$domain" `
                -Department $departments[$i] -AccountPassword $InitialPassword -Enabled $true
            Add-ADGroupMember -Identity "GG-$($departments[$i])" -Members $sam
        }
    }
}

Write-Host "Done. Accounts in the domain: $((Get-ADUser -Filter *).Count) (includes built-in accounts)."
