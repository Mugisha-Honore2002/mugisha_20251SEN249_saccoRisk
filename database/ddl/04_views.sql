-- Name: Mugisha Honore
-- Student ID: 20251SEN249
-- Group: B
-- Project: SACCO Micro-Loan Repayment and Arrears Early-Warning Monitor
-- Phase IV, Task 6: three views. Run after 07_load_tables.sql.
-- RUN AS: mugisha_admin on b_20251sen249_mugisha_sacco_db (SQL Developer, F5).

-- 1. REPORTING VIEW: one readable row per loan, joined from five tables.
--    Outer joins on activity and sector, because loan.activity_id may be NULL (SET NULL rule).
CREATE OR REPLACE VIEW vw_loan_report AS
SELECT l.loan_id, b.branch_name, p.product_name, p.repayment_interval,
       s.sector_name, a.activity_name,
       l.loan_amount, l.currency_code, l.term_months, l.posted_at, l.status
  FROM loan l
  JOIN branch b        ON b.branch_id = l.branch_id
  JOIN loan_product p  ON p.product_id = l.product_id
  LEFT JOIN activity a ON a.activity_id = l.activity_id
  LEFT JOIN sector s   ON s.sector_id = a.sector_id;

-- 2. SUMMARY VIEW (GROUP BY): totals per branch and currency.
--    Amounts are grouped by currency so RWF and USD are never added together.
CREATE OR REPLACE VIEW vw_branch_summary AS
SELECT b.branch_code, b.branch_name, l.currency_code,
       COUNT(*)                                        AS loans,
       SUM(l.loan_amount)                              AS total_loan_amount,
       ROUND(AVG(l.term_months), 1)                    AS avg_term_months,
       SUM(CASE WHEN l.status <> 'ACTIVE' THEN 1 ELSE 0 END) AS loans_not_active
  FROM loan l
  JOIN branch b ON b.branch_id = l.branch_id
 GROUP BY b.branch_code, b.branch_name, l.currency_code;

-- 3. PROTECTED VIEW, WITH READ ONLY: members without their internal id.
--    WITH READ ONLY was chosen (not WITH CHECK OPTION) because this view is for people and tools
--    that only look at the data, such as the Phase VII dashboard. No INSERT, UPDATE or DELETE can
--    go through it. Business rules stay in the tables, procedures and triggers.
CREATE OR REPLACE VIEW vw_member_safe AS
SELECT member_code, gender, join_date
  FROM member
WITH READ ONLY CONSTRAINT ro_vw_member_safe;

-- ---------------------------------------------------------------- QUERY EACH VIEW (screenshot)
SELECT * FROM vw_loan_report ORDER BY loan_id FETCH FIRST 10 ROWS ONLY;
SELECT * FROM vw_branch_summary ORDER BY branch_code, currency_code;
SELECT * FROM vw_member_safe ORDER BY member_code FETCH FIRST 10 ROWS ONLY;

-- Proof that the protected view rejects changes: expect ORA-42399 (cannot perform a DML
-- operation on a read-only view). Run this line alone and screenshot the error.
-- UPDATE vw_member_safe SET gender = 'unknown' WHERE member_code = 'M0000001';