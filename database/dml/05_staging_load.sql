-- Name: Mugisha Honore
-- Student ID: 20251SEN249
-- Group: B
-- Project: SACCO Micro-Loan Repayment and Arrears Early-Warning Monitor
-- Phase IV, Task 7: staging table for the raw Kiva Rwanda file. Every column is text.
-- RUN AS: mugisha_admin, connected to b_20251sen249_mugisha_sacco_db (SQL Developer, F5).
--
-- Source file: data/work/kiva_rw.csv = kiva_loans.csv filtered to country_code = RW (6,735 rows),
-- with two headers renamed because DATE and USE are awkward in Oracle:
--   date -> raw_date, use -> use_text.   No value was changed.

-- Run once. To redo the load, run the DROP first.
-- DROP TABLE stg_kiva_loans PURGE;

CREATE TABLE stg_kiva_loans (
  id                  VARCHAR2(20),
  funded_amount       VARCHAR2(30),
  loan_amount         VARCHAR2(30),
  activity            VARCHAR2(100),
  sector              VARCHAR2(100),
  use_text            VARCHAR2(4000),
  country_code        VARCHAR2(10),
  country             VARCHAR2(100),
  region              VARCHAR2(200),
  currency            VARCHAR2(10),
  partner_id          VARCHAR2(20),
  posted_time         VARCHAR2(40),
  disbursed_time      VARCHAR2(40),
  funded_time         VARCHAR2(40),
  term_in_months      VARCHAR2(20),
  lender_count        VARCHAR2(20),
  tags                VARCHAR2(4000),
  borrower_genders    VARCHAR2(4000),
  repayment_interval  VARCHAR2(30),
  raw_date            VARCHAR2(20)
) TABLESPACE sacco_data;

-- ---------------------------------------------------------------------------
-- LOAD THE FILE NOW (SQL Developer): right-click the table STG_KIVA_LOANS ->
-- Import Data... -> choose data/work/kiva_rw.csv -> header row ticked, delimiter comma,
-- enclosure " -> map columns by name -> Finish. Then run the checks below.
-- ---------------------------------------------------------------------------

-- CHECKS: expected values come from the Phase II profile of the Rwanda subset.
SELECT COUNT(*)                                  AS total_rows,            -- expect 6735
       COUNT(DISTINCT id)                        AS distinct_ids,          -- expect 6735
       SUM(CASE WHEN region IS NULL THEN 1 END)           AS region_null,           -- expect 6138
       SUM(CASE WHEN funded_time IS NULL THEN 1 END)      AS funded_time_null,      -- expect 552
       SUM(CASE WHEN tags IS NULL THEN 1 END)             AS tags_null,             -- expect 1632
       SUM(CASE WHEN borrower_genders IS NULL THEN 1 END) AS borrowers_null,        -- expect 14
       SUM(CASE WHEN use_text IS NULL THEN 1 END)         AS use_null               -- expect 15
  FROM stg_kiva_loans;

SELECT repayment_interval, COUNT(*) AS loans      -- expect irregular 4317, monthly 1459, bullet 959
  FROM stg_kiva_loans GROUP BY repayment_interval ORDER BY loans DESC;

SELECT currency, COUNT(*) AS loans                -- expect RWF 6711, USD 24
  FROM stg_kiva_loans GROUP BY currency;

SELECT COUNT(DISTINCT partner_id) AS partners,    -- expect 8
       COUNT(DISTINCT activity)   AS activities,  -- expect 110
       COUNT(DISTINCT sector)     AS sectors      -- expect 15
  FROM stg_kiva_loans;
