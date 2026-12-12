<!--
Name: Mugisha Honore | Student ID: 20251SEN249 | Group: B
Project: SACCO Micro-Loan Repayment and Arrears Early-Warning Monitor
Phase VI: the weekday and holiday rule, the audit log and the security setup. Run order and test runbook.
-->
# Phase VI: rule, audit and security

**The rule:** employees cannot INSERT, UPDATE or DELETE on weekdays (Monday to Friday) or on public holidays.
The schema owner `MUGISHA_ADMIN` is exempt (setting `EXEMPT_USERS`) so that maintenance and the earlier phases keep
working; every action of the owner is still written to the audit log.

## Run order (as `mugisha_admin`, SQL Developer, F5)

1. `01_phase6_tables.sql` 2. `02_fnc_day_restriction.sql` 3. `03_prc_audit_and_rule.sql` 4. `04_trg_simple_rules.sql`
5. `05_trg_compound_repayment.sql` 6. `06_security_roles_users.sql` 7. `07_prc_search_loans.sql`

## Test runbook

| Test (from the brief) | Admin sets the date (`tests/phase6_set_date.sql`) | Then run | Expected |
|-----------------------|-----------------------------------------------------|----------|----------|
| INSERT, UPDATE, DELETE on a weekday are denied | 2026-12-14 (Monday) | `tests/phase6_officer_dml.sql` as `officer_alice` | three ORA-20100 messages, and the payment too |
| INSERT on a weekend is allowed | 2026-12-12 (Saturday) | same script | ALLOWED |
| INSERT on a holiday is denied | 2026-12-26 (Saturday, Boxing Day) | same script | ORA-20100 "public holidays" |
| Every attempt is in the audit log with the user's name | any | `queries/phase6_audit_queries.sql` | ALLOWED and DENIED rows with `OFFICER_ALICE` |
| The error message is clear | weekday | read the message | says what, where, when and what to do |
| An SQL injection attempt fails | any | `tests/phase6_sql_injection.sql` as admin | S01 to S06 PASS |
| A user without privileges is blocked | any | `tests/phase6_viewer_blocked.sql` as `viewer_carol`, `tests/phase6_auditor.sql` as `auditor_bob` | ORA-00942 / ORA-01031 |
| TKPROF for both traced transactions | n/a | `trace/` scripts | two `tkprof_*.txt` files |

Finish by setting the date back: `UPDATE app_config SET config_value = 'NONE' WHERE config_key = 'SIMULATED_DATE'; COMMIT;`
