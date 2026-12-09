-- Name: Mugisha Honore
-- Student ID: 20251SEN249
-- Group: B
-- Project: SACCO Micro-Loan Repayment and Arrears Early-Warning Monitor
-- Phase IV, Task 5: indexes. Run after 07_load_tables.sql (the data is needed for the plans).
-- RUN AS: mugisha_admin on b_20251sen249_mugisha_sacco_db (SQL Developer, F5 = Run Script).
-- All indexes are stored in sacco_idx. Primary and unique key indexes already exist (02_constraints.sql).
-- The script shows the execution plan of one query BEFORE and AFTER the indexes (screenshot both).

-- ---------------------------------------------------------------- A. PLAN BEFORE
BEGIN
  DBMS_STATS.GATHER_TABLE_STATS(USER, 'LOAN');
  DBMS_STATS.GATHER_TABLE_STATS(USER, 'BRANCH');
END;
/

-- Test query: loans of a small branch (code 319, 45 loans) posted in 2014.
EXPLAIN PLAN SET STATEMENT_ID = 'before' FOR
SELECT COUNT(*) AS loans, SUM(loan_amount) AS total_amount
  FROM loan
 WHERE branch_id = (SELECT branch_id FROM branch WHERE branch_code = 319)
   AND posted_at >= DATE '2014-01-01' AND posted_at < DATE '2015-01-01';

SELECT plan_table_output FROM TABLE(DBMS_XPLAN.DISPLAY(NULL, 'before', 'BASIC +COST'));

-- ---------------------------------------------------------------- B. INDEXES
-- Foreign key columns (Oracle does not index them; joins and cascading deletes need them).
CREATE INDEX idx_activity_sector_id          ON activity (sector_id)           TABLESPACE sacco_idx;  -- join activity to sector
CREATE INDEX idx_loan_product_id             ON loan (product_id)              TABLESPACE sacco_idx;  -- join loan to product
CREATE INDEX idx_loan_activity_id            ON loan (activity_id)             TABLESPACE sacco_idx;  -- join loan to activity, SET NULL rule
CREATE INDEX idx_loan_borrower_member_id     ON loan_borrower (member_id)      TABLESPACE sacco_idx;  -- loans of a member (loan_id is covered by the PK)
CREATE INDEX idx_loan_tag_tag_id             ON loan_tag (tag_id)              TABLESPACE sacco_idx;  -- loans with a tag, cascade from tag
CREATE INDEX idx_guarantor_member_id         ON guarantor (member_id)          TABLESPACE sacco_idx;  -- guarantees given by a member
CREATE INDEX idx_repayment_schedule_id       ON repayment (schedule_id)        TABLESPACE sacco_idx;  -- payments of an instalment
CREATE INDEX idx_risk_assessment_member_id   ON risk_assessment (member_id)    TABLESPACE sacco_idx;  -- scores of a member
CREATE INDEX idx_arrears_alert_loan_id       ON arrears_alert (loan_id)        TABLESPACE sacco_idx;  -- alerts of a loan, cascade from loan
-- (repayment_schedule.loan_id, guarantor.loan_id and loan_borrower.loan_id are covered by the leading column of a PK or UQ index.)

-- Composite: loans per branch in a period. Its first column also covers the foreign key loan.branch_id.
CREATE INDEX idx_loan_branch_posted          ON loan (branch_id, posted_at)    TABLESPACE sacco_idx;
-- Composite: arrears detection scans instalments by due date and status.
CREATE INDEX idx_schedule_due_status         ON repayment_schedule (due_date, status) TABLESPACE sacco_idx;
-- Function-based: case-insensitive tag search, WHERE UPPER(tag_name) = ...
CREATE INDEX idx_tag_upper_tag_name          ON tag (UPPER(tag_name))          TABLESPACE sacco_idx;
-- Function-based: monthly reports group loans by the month they were posted.
CREATE INDEX idx_loan_posted_month           ON loan (TRUNC(posted_at, 'MM'))  TABLESPACE sacco_idx;

-- ---------------------------------------------------------------- C. PLAN AFTER
BEGIN
  DBMS_STATS.GATHER_TABLE_STATS(USER, 'LOAN');
END;
/

EXPLAIN PLAN SET STATEMENT_ID = 'after' FOR
SELECT COUNT(*) AS loans, SUM(loan_amount) AS total_amount
  FROM loan
 WHERE branch_id = (SELECT branch_id FROM branch WHERE branch_code = 319)
   AND posted_at >= DATE '2014-01-01' AND posted_at < DATE '2015-01-01';

SELECT plan_table_output FROM TABLE(DBMS_XPLAN.DISPLAY(NULL, 'after', 'BASIC +COST'));

-- ---------------------------------------------------------------- D. LIST (screenshot)
SELECT index_name, table_name, uniqueness, tablespace_name
  FROM user_indexes
 WHERE table_name <> 'STG_KIVA_LOANS'
 ORDER BY table_name, index_name;
