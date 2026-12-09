-- Name: Mugisha Honore
-- Student ID: 20251SEN249
-- Group: B
-- Project: SACCO Micro-Loan Repayment and Arrears Early-Warning Monitor
-- Phase IV, Task 6: query each view.
SELECT * FROM vw_loan_report ORDER BY loan_id FETCH FIRST 10 ROWS ONLY;
SELECT * FROM vw_branch_summary ORDER BY branch_code, currency_code;
SELECT * FROM vw_member_safe ORDER BY member_code FETCH FIRST 10 ROWS ONLY;
