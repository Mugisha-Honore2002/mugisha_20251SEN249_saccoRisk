-- Name: Mugisha Honore
-- Student ID: 20251SEN249
-- Group: B
-- Project: SACCO Micro-Loan Repayment and Arrears Early-Warning Monitor
-- Phase IV, Task 9: move the cleaned staging data into the 14-table design, parents first.
-- RUN AS: mugisha_admin on b_20251sen249_mugisha_sacco_db (SQL Developer, F5), after 06_clean.sql.
-- Real data: sector, activity, branch, loan, member (gender), loan_borrower, tag, loan_tag.
-- Assumed or generated, and labelled as such:
--   loan_product: 3 rows, one per repayment interval. Limits are the largest values seen in the
--                 Rwanda data. Interest rates (18, 18, 20) are ASSUMPTIONS, not Kiva data.
--   branch_name:  'Branch <partner id>' (generated).
--   member_code:  'M' + a running number (anonymous). join_date: 30 to 759 days before the loan's
--                 posting date, from a fixed formula (generated, not random, so it can be repeated).
--   the 14 loans with no borrower list get one member of unknown gender.

ALTER SESSION SET NLS_NUMERIC_CHARACTERS = '.,';

-- TO REDO (uncomment, run once, then run this script again):
-- DELETE FROM loan_tag; DELETE FROM loan_borrower; DELETE FROM member; DELETE FROM tag;
-- DELETE FROM loan; DELETE FROM loan_product; DELETE FROM branch; DELETE FROM activity;
-- DELETE FROM sector; COMMIT;
-- DROP TABLE stg_borrower PURGE; DROP TABLE stg_loan_tag PURGE;

-- Work tables: the two list columns split into one row per value.
CREATE TABLE stg_borrower TABLESPACE sacco_data AS
SELECT x.loan_id, x.borrower_seq, x.gender, x.posted_date,
       'M' || LPAD(ROW_NUMBER() OVER (ORDER BY x.loan_id, x.borrower_seq), 7, '0') AS member_code
  FROM (SELECT TO_NUMBER(s.id) AS loan_id, lv.n AS borrower_seq,
               LOWER(TRIM(REGEXP_SUBSTR(s.borrower_genders, '[^,]+', 1, lv.n))) AS gender,
               TO_DATE(SUBSTR(s.posted_time, 1, 19), 'YYYY-MM-DD HH24:MI:SS') AS posted_date
          FROM stg_kiva_loans s
          JOIN (SELECT LEVEL AS n FROM dual CONNECT BY LEVEL <= 100) lv
            ON lv.n <= REGEXP_COUNT(s.borrower_genders, ',') + 1
         WHERE s.borrower_genders IS NOT NULL
        UNION ALL
        SELECT TO_NUMBER(s.id), 1, 'unknown',
               TO_DATE(SUBSTR(s.posted_time, 1, 19), 'YYYY-MM-DD HH24:MI:SS')
          FROM stg_kiva_loans s
         WHERE s.borrower_genders IS NULL) x
 WHERE x.gender IS NOT NULL;

CREATE TABLE stg_loan_tag TABLESPACE sacco_data AS
SELECT TO_NUMBER(s.id) AS loan_id,
       TRIM(REGEXP_SUBSTR(s.tags, '[^,]+', 1, lv.n)) AS tag_name
  FROM stg_kiva_loans s
  JOIN (SELECT LEVEL AS n FROM dual CONNECT BY LEVEL <= 100) lv
    ON lv.n <= REGEXP_COUNT(s.tags, ',') + 1
 WHERE s.tags IS NOT NULL;

-- 1. Parents
INSERT INTO sector (sector_name)
SELECT DISTINCT sector FROM stg_kiva_loans;

INSERT INTO activity (activity_name, sector_id)
SELECT DISTINCT s.activity, sec.sector_id
  FROM stg_kiva_loans s JOIN sector sec ON sec.sector_name = s.sector;

INSERT INTO branch (branch_code, branch_name)
SELECT DISTINCT TO_NUMBER(partner_id), 'Branch ' || TO_NUMBER(partner_id)
  FROM stg_kiva_loans;

INSERT INTO loan_product (product_name, repayment_interval, interest_rate, max_amount, max_term_months)
VALUES ('Monthly instalment loan', 'monthly',   18, 16975, 41);
INSERT INTO loan_product (product_name, repayment_interval, interest_rate, max_amount, max_term_months)
VALUES ('Bullet loan',             'bullet',    18, 50000, 25);
INSERT INTO loan_product (product_name, repayment_interval, interest_rate, max_amount, max_term_months)
VALUES ('Irregular repayment loan','irregular', 20, 25000, 40);

-- 2. Loans
INSERT INTO loan (loan_id, branch_id, product_id, activity_id, loan_amount, funded_amount,
                  currency_code, purpose_text, term_months, lender_count, region_name,
                  posted_at, disbursed_at, funded_at)
SELECT TO_NUMBER(s.id), br.branch_id, lp.product_id, act.activity_id,
       TO_NUMBER(s.loan_amount), TO_NUMBER(s.funded_amount),
       s.currency, s.use_text, TO_NUMBER(s.term_in_months), TO_NUMBER(s.lender_count), s.region,
       TO_DATE(SUBSTR(s.posted_time, 1, 19),    'YYYY-MM-DD HH24:MI:SS'),
       TO_DATE(SUBSTR(s.disbursed_time, 1, 19), 'YYYY-MM-DD HH24:MI:SS'),
       TO_DATE(SUBSTR(s.funded_time, 1, 19),    'YYYY-MM-DD HH24:MI:SS')
  FROM stg_kiva_loans s
  JOIN branch br        ON br.branch_code = TO_NUMBER(s.partner_id)
  JOIN loan_product lp  ON lp.repayment_interval = s.repayment_interval
  JOIN activity act     ON act.activity_name = s.activity;

-- 3. Members and their links to loans
INSERT INTO member (member_code, gender, join_date)
SELECT member_code, gender,
       TRUNC(posted_date) - (30 + MOD(TO_NUMBER(SUBSTR(member_code, 2)) * 37, 730))
  FROM stg_borrower;

INSERT INTO loan_borrower (loan_id, member_id)
SELECT b.loan_id, m.member_id
  FROM stg_borrower b JOIN member m ON m.member_code = b.member_code;

-- 4. Tags and their links to loans
INSERT INTO tag (tag_name)
SELECT DISTINCT tag_name FROM stg_loan_tag WHERE tag_name IS NOT NULL;

INSERT INTO loan_tag (loan_id, tag_id)
SELECT DISTINCT t.loan_id, tg.tag_id
  FROM stg_loan_tag t JOIN tag tg ON tg.tag_name = t.tag_name;

COMMIT;

-- Row counts (screenshot). Expected: sector 15, activity 110, branch 8, loan_product 3,
-- loan 6735, member 51852, loan_borrower 51852, tag 34, loan_tag about 18584.
SELECT 'SECTOR' AS table_name, COUNT(*) AS rows_loaded FROM sector
UNION ALL SELECT 'ACTIVITY',      COUNT(*) FROM activity
UNION ALL SELECT 'BRANCH',        COUNT(*) FROM branch
UNION ALL SELECT 'LOAN_PRODUCT',  COUNT(*) FROM loan_product
UNION ALL SELECT 'LOAN',          COUNT(*) FROM loan
UNION ALL SELECT 'MEMBER',        COUNT(*) FROM member
UNION ALL SELECT 'LOAN_BORROWER', COUNT(*) FROM loan_borrower
UNION ALL SELECT 'TAG',           COUNT(*) FROM tag
UNION ALL SELECT 'LOAN_TAG',      COUNT(*) FROM loan_tag;
