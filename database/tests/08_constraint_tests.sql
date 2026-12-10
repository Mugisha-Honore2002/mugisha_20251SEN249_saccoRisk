-- Name: Mugisha Honore
-- Student ID: 20251SEN249
-- Group: B
-- Project: SACCO Micro-Loan Repayment and Arrears Early-Warning Monitor
-- Phase IV, Task 3: prove that every constraint type rejects bad data.
-- RUN AS: mugisha_admin on b_20251sen249_mugisha_sacco_db (SQL Developer, F5).
-- Each test is EXPECTED TO FAIL with the Oracle error written in its comment. The script
-- continues after each error. Every change is rolled back, so no data is changed.

-- 1. PRIMARY KEY: reuse an existing sector_id.  Expect ORA-00001 (PK_SECTOR).
INSERT INTO sector (sector_id, sector_name)
SELECT sector_id, 'PK test' FROM sector FETCH FIRST 1 ROW ONLY;
ROLLBACK;

-- 2. FOREIGN KEY: an activity whose sector does not exist.  Expect ORA-02291 (FK_ACTIVITY_SECTOR).
INSERT INTO activity (activity_name, sector_id) VALUES ('FK test', -1);
ROLLBACK;

-- 3. NOT NULL: a branch without a name.  Expect ORA-01400 (BRANCH_NAME).
INSERT INTO branch (branch_code, branch_name) VALUES (999, NULL);
ROLLBACK;

-- 4. UNIQUE: a second sector with an existing name.  Expect ORA-00001 (UQ_SECTOR_SECTOR_NAME).
INSERT INTO sector (sector_name)
SELECT sector_name FROM sector FETCH FIRST 1 ROW ONLY;
ROLLBACK;

-- 5a. CHECK on INSERT: a repayment interval that is not allowed.  Expect ORA-02290 (CK_LOAN_PRODUCT_REPAYMENT_INTERVAL).
INSERT INTO loan_product (product_name, repayment_interval, interest_rate, max_amount, max_term_months)
VALUES ('CK test', 'weekly', 10, 1000, 12);
ROLLBACK;

-- 5b. CHECK on UPDATE: a loan term of zero months (only this check can fail).  Expect ORA-02290 (CK_LOAN_TERM_MONTHS).
UPDATE loan SET term_months = 0 WHERE loan_id = (SELECT MIN(loan_id) FROM loan);
ROLLBACK;

-- 5c. CHECK on UPDATE: funded amount larger than the loan.  Expect ORA-02290 (CK_LOAN_FUNDED_AMOUNT).
UPDATE loan SET funded_amount = loan_amount + 1 WHERE loan_id = (SELECT MIN(loan_id) FROM loan);
ROLLBACK;

-- 6. DEFAULT: a default cannot be rejected, so show that it is applied.
--    The new member gets gender 'unknown' without it being written.
INSERT INTO member (member_code, join_date) VALUES ('TEST_DEFAULT', SYSDATE);
SELECT member_code, gender FROM member WHERE member_code = 'TEST_DEFAULT';
ROLLBACK;

-- Table constraints (P, U, R, C) are still enabled and validated after the tests: the count must be 0.
-- A WITH READ ONLY view (type O) is always shown as NOT VALIDATED, so it is not counted here.
SELECT COUNT(*) AS not_enabled_or_validated
  FROM user_constraints
 WHERE table_name <> 'STG_KIVA_LOANS' AND constraint_type IN ('P','U','R','C')
   AND (status <> 'ENABLED' OR validated <> 'VALIDATED');