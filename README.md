# IAM Risk Assessment and Control Mapping: GlobalCorp Active Directory Lab

I built an Active Directory environment for a fictional company, audited its identity and access management (IAM), recorded the risks, mapped each one to recognised security controls, fixed them, and measured the result.

## Summary

* I found and documented **9 IAM risks**, four of them rated Critical.
* I scored each risk by likelihood and impact and mapped it to **NIST SP 800-53 Rev. 5, NIST CSF 2.0, ISO/IEC 27001:2022 and CIS Controls v8**.
* **8 of the 9 risks are closed and verified.** The ninth (local administrator sprawl) is reduced, with Windows LAPS planned to finish it.
* PingCastle's Domain Risk Level fell from **85/100 to 75/100** after the first remediation pass. The average score in my register fell from **16.3 to 4.2**.
* I wrote an IAM policy, a joiner-mover-leaver procedure and a quarterly access review template.

## Environment

|Component|Detail|
|-|-|
|Hypervisor|Oracle VirtualBox on two laptops, bridged networking|
|DC01|Windows Server 2022, domain controller for `globalcorp.local`|
|WS01|Windows 11 Enterprise, domain-joined workstation|
|Directory|5 departments (HR, Finance, IT, Sales, Legal), 50 users, department security groups|
|Tools|PowerShell (AD module), PingCastle 4.1.2.0 (free edition)|

## Method

1. Built the domain and populated it with users, groups and OUs.
2. Planted nine realistic IAM weaknesses.
3. Collected evidence with PowerShell and ran a PingCastle health check.
4. Scored each risk and recorded it in the risk register.
5. Mapped each risk to NIST, ISO 27001 and CIS controls.
6. Remediated, then re-ran the same checks to prove the fixes.
7. Wrote the governance documents.

## Findings

|ID|Risk|Rating before|Status|
|-|-|-|-|
|R-001|Weak password and lockout policy|Critical|Closed|
|R-002|Shared administrator account|Critical|Closed|
|R-003|Excessive Domain Admins membership|Critical|Closed|
|R-004|Over-privileged, Kerberoastable service account|Critical|Closed (SPN remains; residual Medium accepted)|
|R-005|Privilege creep|High|Closed|
|R-006|Leavers' accounts still active|High|Closed|
|R-007|Passwords set never to expire|Medium|Closed (documented exceptions)|
|R-008|Guest account enabled|Medium|Closed|
|R-009|Local administrator sprawl on workstations|High|In progress|

One user combined three of these weaknesses: Domain Admin, extra access to Finance, HR and IT groups, and local admin on a workstation. That single account shows how small permission mistakes add up to full domain control.

## Results

|PingCastle indicator|Before|After|
|-|-|-|
|Stale Objects|56|40|
|Privileged Accounts|50|50|
|Trusts|0|0|
|Anomalies|85|75|
|**Domain Risk Level**|**85**|**75**|

## What remains

The remaining PingCastle findings are real, and I list them rather than hide them: no Windows LAPS for local admin passwords, Domain Admins still a local administrator on workstations, and areas I did not touch, such as audit policy and legacy authentication protocols. Next steps are Windows LAPS, a tiered admin model, MFA for admin access, and a second re-test.

## Repository contents

```
evidence/
  before/          Exported audit files (E1 to E9)
  after/           The same checks after remediation
screenshots/       Named by risk ID, e.g. R-001\\\_password-policy\\\_before.png
risk-register/     IAM\\\_Risk\\\_Register.xlsx (register, control mapping, heat map, scoring guide)
policies/          IAM policy pack: policy, joiner-mover-leaver procedure, access review template
scripts/           PowerShell to build the lab, plant weaknesses, collect evidence and remediate
```

## Limitations

* This is a lab built on a fictional company. The weaknesses were planted on purpose, and the scores are my own judgement, not a formal audit.
* The lab was deliberately weakened. Do not expose it to the internet.
* The PingCastle free edition prohibits commercial packaging, so I include screenshots and a written analysis instead of the raw HTML report.
* The accounts and passwords in the lab are fictional. Do not reuse them.

## Standards referenced

NIST SP 800-53 Rev. 5, NIST CSF 2.0, ISO/IEC 27001:2022 Annex A, CIS Controls v8, and NIST SP 800-63B for password guidance.

## Author

Abdulqudus Sulaimon

https://github.com/Otunbagentle

