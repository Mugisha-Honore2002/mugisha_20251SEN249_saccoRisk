-- Name: Mugisha Honore
-- Student ID: 20251SEN249
-- Group: B
-- Project: SACCO Micro-Loan Repayment and Arrears Early-Warning Monitor
-- Phase IV, Task 5: execution plan of one query BEFORE and AFTER an index.
-- RUN AS: mugisha_admin on b_20251sen249_mugisha_sacco_db (SQL Developer, F5). Safe to run more than once.
-- The index idx_loan_borrower_member_id already exists. To show the "before" plan without dropping
-- it, it is made INVISIBLE (the optimizer then ignores it), then made VISIBLE again for the "after" plan.
-- Query: the loans of one member, found through the junction table (a very selective lookup).

BEGIN
  DBMS_STATS.GATHER_TABLE_STATS(USER, 'LOAN_BORROWER');
  DBMS_STATS.GATHER_TABLE_STATS(USER, 'MEMBER');
END;
/

-- BEFORE: index invisible
ALTER INDEX idx_loan_borrower_member_id INVISIBLE;

EXPLAIN PLAN SET STATEMENT_ID = 'idx_before' FOR
SELECT m.member_code, lb.loan_id
  FROM member m JOIN loan_borrower lb ON lb.member_id = m.member_id
 WHERE m.member_code = 'M0010000';

SELECT plan_table_output FROM TABLE(DBMS_XPLAN.DISPLAY(NULL, 'idx_before', 'BASIC +COST'));

-- AFTER: index visible again
ALTER INDEX idx_loan_borrower_member_id VISIBLE;

EXPLAIN PLAN SET STATEMENT_ID = 'idx_after' FOR
SELECT m.member_code, lb.loan_id
  FROM member m JOIN loan_borrower lb ON lb.member_id = m.member_id
 WHERE m.member_code = 'M0010000';

SELECT plan_table_output FROM TABLE(DBMS_XPLAN.DISPLAY(NULL, 'idx_after', 'BASIC +COST'));

-- Leave the index visible (check): VISIBILITY must be VISIBLE.
SELECT index_name, visibility FROM user_indexes WHERE index_name = 'IDX_LOAN_BORROWER_MEMBER_ID';