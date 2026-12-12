<!--
Name: Mugisha Honore | Student ID: 20251SEN249 | Group: B
Project: SACCO Micro-Loan Repayment and Arrears Early-Warning Monitor
Phase V: recorded test results. Run tests/phase5_tests.sql, then fill the Actual and Result columns
from the last query of that script (table tst_results) and keep the screenshot in screenshots/.
-->
# Phase V test results

| ID | Test | Expected | Actual | Result |
|----|------|----------|--------|--------|
| T01 | Monthly loan: one instalment per month of the term | the loan's term | | |
| T02 | Instalments add up exactly to the total payable | fnc_total_payable | | |
| T03 | Bullet loan: exactly one instalment | 1 | | |
| T04 | Bullet loan: due at the end of the term | date of term end | | |
| T05 | Full payment sets the instalment to PAID | PAID | | |
| T06a | Payment 0.01 short sets PARTIAL | PARTIAL | | |
| T06b | Paying the last 0.01 sets PAID | PAID | | |
| T07 | Overpayment is rejected | -20005 | | |
| T08 | A payment of zero is rejected | -20004 | | |
| T09 | Payment on an unknown instalment is rejected | -20003 | | |
| T10 | Schedule for an unknown loan is rejected | -20001 | | |
| T11 | A second schedule for the same loan is rejected | -20002 | | |
| T12 | Risk score of an unknown member is rejected | -20006 | | |
| T13 | A missing setting is reported | -20007 | | |
| T14 | Paying the only instalment closes the loan | CLOSED | | |
| T15a | Days past due on the due date | 0 | | |
| T15b | Days past due the day after | 1 | | |
| T15c | Days past due 45 days after | 45 | | |
| T16 | PAR group at 29, 30, 59, 60, 89, 90 days | 0,30,30,60,60,90 | | |
| T17a | A failure part-way is reported as ORA-20009 | -20009 | | |
| T17b | A failure part-way leaves no instalment behind | 0 | | |
| T18 | Risk score of a member with history is in 0 to 100 | in range | | |
| T19 | The daily cycle raised open arrears alerts | yes | | |
| T20 | Every loan with an open alert is IN_ARREARS or DEFAULTED | 0 | | |
