<!--
Name: Mugisha Honore | Student ID: 20251SEN249 | Group: B
Project: SACCO Micro-Loan Repayment and Arrears Early-Warning Monitor
Phase V: design answers (written before the code; the code follows them), run order and results.
-->
# Phase V: PL/SQL development

## What was built

| Kind | Objects |
|------|---------|
| Settings table | `app_config` (reporting date, PAR limits, risk weights, demo size) |
| Procedures (5) | `prc_generate_schedule`, `prc_record_repayment`, `prc_flag_arrears` (explicit cursor), `prc_assess_member_risk`, `prc_generate_demo_history` |
| Functions (5) | `fnc_get_config`, `fnc_total_payable`, `fnc_days_past_due`, `fnc_par_bucket`, `fnc_calc_risk_score` |
| Package (1) | `pkg_sacco_loans`: public `run_daily_cycle`, `par_ratio`, error codes, date format. Private: `get_as_of` |
| Window functions (5) | `RANK`, `LAG`, running `SUM() OVER`, `NTILE`, `RATIO_TO_REPORT` / `DENSE_RANK` (folder `analytics/`) |

## Run order (SQL Developer, connected as `mugisha_admin`, F5 on each file)

1. `00_app_config.sql`
2. `packages/01_pkg_sacco_loans_spec.sql`
3. `functions/01` to `05`
4. `procedures/01` to `05`
5. `packages/02_pkg_sacco_loans_body.sql`
6. `07_compile_check.sql` (proof that everything compiled)
7. `06_build_demo_data.sql` (synthetic history and the first daily cycle)
8. `../tests/phase5_tests.sql`, then the five files in `analytics/`

## Decisions this phase rests on

- Schedules, guarantors and payments exist only for the **500 earliest-posted loans**, and are **synthetic** (Kiva has no repayment data). The rules are fixed formulas so the result can be repeated.
- "Today" is the setting `REPORTING_DATE` = 2014-07-31, not `SYSDATE`: the loans are from 2014, so with today's date every instalment would be overdue.
- Instalments: monthly and irregular loans get equal monthly instalments, a bullet loan gets one at the end of the term; interest is simple interest at the product rate (the rates are assumptions).
- Amounts are used as stored. The file does not say whether they are in the loan's currency or in dollars, so PAR figures should be read as relative, not as money.

## Design questions

**1. Which business problem does each procedure and function solve, and why in the database?**

| Subprogram | Problem it solves |
|------------|-------------------|
| `prc_generate_schedule` | Turns an approved loan into the instalments the member must pay |
| `prc_record_repayment` | Applies a payment to an instalment and keeps the instalment and loan status correct |
| `prc_flag_arrears` | Finds overdue loans and raises PAR30/60/90 alerts so officers act early |
| `prc_assess_member_risk` | Stores a risk score and band for a member |
| `prc_generate_demo_history` | Builds the synthetic history the system is demonstrated on |
| `fnc_total_payable` | Amount plus interest for a loan |
| `fnc_days_past_due` | How late an instalment is on a given date |
| `fnc_par_bucket` | Puts a delay into the 30, 60 or 90 group |
| `fnc_calc_risk_score` | Risk score from late payments, delay, loan size and guarantor cover |
| `fnc_get_config` | Reads a setting |

The rules must give the same answer whoever calls them: the dashboard, an APEX screen or a script. Putting them in the database also keeps the data and the logic together (one round trip, one transaction) and lets the triggers of Phase VI rely on the same code.

**2. How does the code survive a column type or size change?** Parameters and variables copy the column's type with `%TYPE` (for example `loan.loan_id%TYPE`, `repayment.amount_paid%TYPE`), so a change to the column needs no code change. Computed values use plain `NUMBER`, and no length is written into the code.

**3. Which values may change, and how are they kept out of the code?** The reporting date, the PAR limits (30, 60, 90), the default limit (180 days), the risk band limits, the four risk weights and the demo size are rows of `app_config`, read with `fnc_get_config`. The date format and the error codes are constants in the package specification. What is still in the code is the structure of the rules (simple interest, one instalment per month) and the fixed formulas of the synthetic payment history, which are documented in the procedure header.

**4. Which Oracle errors can each subprogram raise, and what does the user see?**

| Subprogram | Possible problem | The user sees |
|------------|------------------|---------------|
| `fnc_get_config` | No such key (NO_DATA_FOUND) | ORA-20007 "Missing setting in app_config: KEY" |
| `fnc_par_bucket`, risk procedures | A setting is not a number (INVALID_NUMBER, VALUE_ERROR) | ORA-20007 "A PAR setting in app_config is not a number" |
| `fnc_total_payable`, `prc_generate_schedule` | Loan does not exist | ORA-20001 "Loan not found: id" |
| `prc_generate_schedule` | Schedule already exists | ORA-20002 "Loan id already has a schedule" |
| `fnc_days_past_due`, `prc_record_repayment` | Instalment does not exist | ORA-20003 "Instalment not found: id" |
| `prc_record_repayment` | Amount is zero, negative or empty | ORA-20004 "A payment must be greater than zero" |
| `prc_record_repayment` | Amount is more than what is due | ORA-20005 "Payment of x is more than the y still due" |
| `prc_record_repayment` | Instalment already paid | ORA-20008 |
| `fnc_calc_risk_score`, `prc_assess_member_risk` | Member does not exist | ORA-20006 "Member not found: id" |
| all | Anything else (check constraint, lock, space, ...) | ORA-20009 "... could not be saved; nothing was changed. Oracle said: ..." |

Every subprogram has an exception handler. Application errors (-20001 to -20009) are re-raised unchanged; any other Oracle error is wrapped in ORA-20009 with the original message, after the work of that subprogram has been undone.

**5. Where does COMMIT happen?** Never inside the procedures and functions. Each procedure sets a `SAVEPOINT` and, on any error, rolls back to it, so it is all-or-nothing on its own, but the **caller** decides when to commit, so several calls can be combined in one transaction. The outermost programs commit: `pkg_sacco_loans.run_daily_cycle` (a batch job that owns its transaction) and the build script `06_build_demo_data.sql`. The tests roll back.

**6. What does each window-function result tell the business?**

| Query | Tells the business | Decision |
|-------|-------------------|----------|
| 01 `RANK` + `RATIO_TO_REPORT` | Which branches hold the most overdue balance, and their share | Where collections start |
| 02 `LAG` | Who pays later or less than their previous payment | Call before the next instalment is missed |
| 03 running `SUM() OVER` | Cumulative lending per month and currency | Liquidity planning |
| 04 `NTILE` | The riskiest quarter of members by latest score | Closer follow-up, smaller limits |
| 05 `RATIO_TO_REPORT` + `DENSE_RANK` | Share of lending per sector | Sector limits to spread risk |

**7. How is it proved that every object compiled?** `07_compile_check.sql` lists the objects and their status (all VALID), selects from `USER_ERRORS` (no rows) and counts invalid objects in the schema (0). Screenshot: `screenshots/phase5_01_compile_check.png`.

**8. Naming convention.** `prc_` procedures, `fnc_` functions, `pkg_` packages, `c_` cursors (and `cp_` for cursor parameters), `e_`/`k_err_` exceptions and error codes, `k_` constants, `p_` input parameters, `o_` output parameters, `v_` local variables, `l_` collections, `sp_` savepoints, `tst_` test objects. One prefix per kind makes the role of a name clear at a glance, keeps names from clashing with column names inside SQL, and lets a reader find every object of a kind.

## Testing

`tests/phase5_tests.sql` runs 24 checks and stores each in `tst_results` with the expected value, the actual value and PASS or FAIL.

| Question | Where |
|----------|-------|
| Normal inputs that must succeed | T01, T02, T05, T14, T18, T19 |
| Edge cases on the boundaries | T03 and T04 (bullet loan), T06 (0.01 short, then the last 0.01), T15 (0 and 1 day late), T16 (PAR limits 29/30/59/60/89/90) |
| Invalid inputs and the error each raises | T07 to T13 (ORA-20005, 20004, 20003, 20001, 20002, 20006, 20007) |
| How a reader compares expected and actual | The final `SELECT` of `tst_results` (screenshot `phase5_03_tests.png`) |
| A transaction that fails part-way leaves the data unchanged | T17: a tiny loan gets 11 instalments, the 12th breaks a check constraint, and zero instalments remain |
