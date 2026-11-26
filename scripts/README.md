# Scripts

PowerShell used to build, weaken, audit and fix the GlobalCorp lab. **Lab use only.**
No passwords are stored in these files: each script prompts for what it needs.

| Order | Script | Run on | What it does |
|---|---|---|---|
| 1 | `populate-users.ps1` | Domain controller | Creates OUs, department groups and 50 users |
| 2 | `plant-weaknesses.ps1` | Domain controller | Plants weaknesses W1 to W9 (W9 is a workstation command in the script) |
| 3 | `collect-evidence.ps1` | Domain controller | Exports evidence E1 to E8 (use `-OutputFolder C:\Evidence_After` for the re-test) |
| 4 | `remediate.ps1` | Domain controller | Fixes R-001 to R-008 (R-009 command is in the script) |

Requirements: Windows Server with Active Directory Domain Services, an elevated PowerShell session,
and the ActiveDirectory module (installed on a domain controller by default).
Take a VM snapshot before running scripts 2 and 4.
