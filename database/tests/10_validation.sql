-- Name: Mugisha Honore
-- Student ID: 20251SEN249
-- Group: B
-- Project: SACCO Micro-Loan Repayment and Arrears Early-Warning Monitor
-- Phase IV, Task 10: validate the load.
-- RUN AS: mugisha_admin on b_20251sen249_mugisha_sacco_db (SQL Developer, F5).

-- A. Row counts: staging against the tables. A difference of 0 means nothing was lost.
SELECT 'loans' AS item,
       (SELECT COUNT(*) FROM stg_kiva_loans) AS staging,
       (SELECT COUNT(*) FROM loan) AS in_tables FROM dual
UNION ALL SELECT 'distinct sectors',    (SELECT COUNT(DISTINCT sector) FROM stg_kiva_loans),     (SELECT COUNT(*) FROM sector) FROM dual
UNION ALL SELECT 'distinct activities', (SELECT COUNT(DISTINCT activity) FROM stg_kiva_loans),   (SELECT COUNT(*) FROM activity) FROM dual
UNION ALL SELECT 'distinct partners',   (SELECT COUNT(DISTINCT partner_id) FROM stg_kiva_loans), (SELECT COUNT(*) FROM branch) FROM dual
UNION ALL SELECT 'borrower entries',    (SELECT COUNT(*) FROM stg_borrower),                     (SELECT COUNT(*) FROM loan_borrower) FROM dual
UNION ALL SELECT 'members',             (SELECT COUNT(*) FROM stg_borrower),                     (SELECT COUNT(*) FROM member) FROM dual
UNION ALL SELECT 'distinct tags',       (SELECT COUNT(DISTINCT tag_name) FROM stg_loan_tag),     (SELECT COUNT(*) FROM tag) FROM dual
-- Tag entries differ on purpose: the same tag can be listed twice on one loan, but a loan can
-- carry a tag only once (primary key of loan_tag). Compare with the distinct pairs below.
UNION ALL SELECT 'tag entries (raw)',   (SELECT COUNT(*) FROM stg_loan_tag),                     (SELECT COUNT(*) FROM loan_tag) FROM dual
UNION ALL SELECT 'tag pairs (distinct)',(SELECT COUNT(DISTINCT loan_id || '|' || tag_name) FROM stg_loan_tag), (SELECT COUNT(*) FROM loan_tag) FROM dual;

-- B. Orphans: no child row may be missing its parent. Every count must be 0.
SELECT 'activity -> sector' AS check_name, COUNT(*) AS orphans FROM activity c
 WHERE NOT EXISTS (SELECT 1 FROM sector p WHERE p.sector_id = c.sector_id)
UNION ALL SELECT 'loan -> branch', COUNT(*) FROM loan c
 WHERE NOT EXISTS (SELECT 1 FROM branch p WHERE p.branch_id = c.branch_id)
UNION ALL SELECT 'loan -> loan_product', COUNT(*) FROM loan c
 WHERE NOT EXISTS (SELECT 1 FROM loan_product p WHERE p.product_id = c.product_id)
UNION ALL SELECT 'loan -> activity (when set)', COUNT(*) FROM loan c
 WHERE c.activity_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM activity p WHERE p.activity_id = c.activity_id)
UNION ALL SELECT 'loan_borrower -> loan', COUNT(*) FROM loan_borrower c
 WHERE NOT EXISTS (SELECT 1 FROM loan p WHERE p.loan_id = c.loan_id)
UNION ALL SELECT 'loan_borrower -> member', COUNT(*) FROM loan_borrower c
 WHERE NOT EXISTS (SELECT 1 FROM member p WHERE p.member_id = c.member_id)
UNION ALL SELECT 'loan_tag -> loan', COUNT(*) FROM loan_tag c
 WHERE NOT EXISTS (SELECT 1 FROM loan p WHERE p.loan_id = c.loan_id)
UNION ALL SELECT 'loan_tag -> tag', COUNT(*) FROM loan_tag c
 WHERE NOT EXISTS (SELECT 1 FROM tag p WHERE p.tag_id = c.tag_id);

-- C. Business sense. Every count must be 0.
SELECT 'loans without a borrower' AS check_name, COUNT(*) AS rows_found FROM loan l
 WHERE NOT EXISTS (SELECT 1 FROM loan_borrower lb WHERE lb.loan_id = l.loan_id)
UNION ALL SELECT 'members without a loan', COUNT(*) FROM member m
 WHERE NOT EXISTS (SELECT 1 FROM loan_borrower lb WHERE lb.member_id = m.member_id)
UNION ALL SELECT 'loans above the product amount limit', COUNT(*) FROM loan l
  JOIN loan_product p ON p.product_id = l.product_id WHERE l.loan_amount > p.max_amount
UNION ALL SELECT 'loans longer than the product term limit', COUNT(*) FROM loan l
  JOIN loan_product p ON p.product_id = l.product_id WHERE l.term_months > p.max_term_months
UNION ALL SELECT 'members joined after their loan was posted', COUNT(*) FROM member m
  JOIN loan_borrower lb ON lb.member_id = m.member_id
  JOIN loan l ON l.loan_id = lb.loan_id WHERE m.join_date > l.posted_at;

-- D. Table constraints (P, U, R, C) enabled and validated, and none with a system name. Both must be 0.
-- (The WITH READ ONLY view constraint, type O, is always NOT VALIDATED, so it is not counted.)
SELECT COUNT(*) AS not_enabled_or_validated FROM user_constraints
 WHERE table_name <> 'STG_KIVA_LOANS' AND constraint_type IN ('P','U','R','C')
   AND (status <> 'ENABLED' OR validated <> 'VALIDATED');
SELECT COUNT(*) AS system_named FROM user_constraints
 WHERE table_name <> 'STG_KIVA_LOANS' AND generated = 'GENERATED NAME';