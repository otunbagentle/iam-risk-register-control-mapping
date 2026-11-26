# Evidence

| ID | File | Supports | What it shows |
|---|---|---|---|
| E1 | `E1_stale_accounts.csv` | R-006 | Enabled accounts never used or inactive 90+ days (lab accounts have never signed in, so focus on the four leavers) |
| E2 | `E2_privileged_members.csv` | R-002, R-003, R-004 | Members of Domain Admins, Enterprise Admins, Schema Admins and Administrators |
| E3 | `E3_pwd_never_expires.csv` | R-007 | Enabled accounts whose password never expires |
| E4 | `E4_kerberoastable.csv` | R-004 | Accounts with an SPN (`krbtgt` always has one and is not a finding) |
| E5 | `E5_password_policy.txt` | R-001 | Domain password and lockout policy |
| E6 | `E6_guest.csv` | R-008 | Whether the Guest account is enabled |
| E7 | `E7_privilege_creep.csv` | R-005 | Users belonging to the most groups |
| E8 | `E8_leavers_enabled.csv` | R-006 | Leaver accounts and whether they are still enabled |
| E9 | `E9_local_admins.txt` | R-009 | Local administrators on the workstation |

`before/` holds the first collection and `after/` holds the re-test.

The PingCastle HTML reports are **not** included (the free edition's terms restrict commercial packaging).
The PingCastle results appear in `screenshots/` and the main README.
