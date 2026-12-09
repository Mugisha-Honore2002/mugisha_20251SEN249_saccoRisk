-- Name: Mugisha Honore
-- Student ID: 20251SEN249
-- Group: B
-- Project: SACCO Micro-Loan Repayment and Arrears Early-Warning Monitor
-- Phase IV, Task 4: demonstrate the three delete rules. Every change is rolled back.
-- RUN AS: mugisha_admin on b_20251sen249_mugisha_sacco_db (SQL Developer, F5).
-- Run this BEFORE the schedules and payments are generated in Phase V: after that, deleting a
-- loan is blocked by its schedule (NO ACTION), which is the intended protection.
--
-- Key updates without ON UPDATE CASCADE (not available in Oracle): ids here come from sequences
-- and never change. If a natural key must change, do it in one transaction: insert the parent
-- with the new key, update the children to point to it, then delete the old parent. For a rare
-- case, a foreign key can be created DEFERRABLE so parent and children are changed together
-- and checked at COMMIT.

-- A. ON DELETE CASCADE: deleting loan 657116 also deletes its borrower link and its tags.
SELECT 'before' AS stage,
       (SELECT COUNT(*) FROM loan_borrower WHERE loan_id = 657116) AS borrower_links,
       (SELECT COUNT(*) FROM loan_tag      WHERE loan_id = 657116) AS tag_links
  FROM dual;
DELETE FROM loan WHERE loan_id = 657116;
SELECT 'after delete' AS stage,
       (SELECT COUNT(*) FROM loan_borrower WHERE loan_id = 657116) AS borrower_links,
       (SELECT COUNT(*) FROM loan_tag      WHERE loan_id = 657116) AS tag_links
  FROM dual;
ROLLBACK;
SELECT 'after rollback' AS stage,
       (SELECT COUNT(*) FROM loan_borrower WHERE loan_id = 657116) AS borrower_links,
       (SELECT COUNT(*) FROM loan_tag      WHERE loan_id = 657116) AS tag_links
  FROM dual;

-- B. ON DELETE SET NULL: deleting an activity keeps its loans, with activity_id set to NULL.
SELECT a.activity_id, a.activity_name,
       (SELECT COUNT(*) FROM loan l WHERE l.activity_id = a.activity_id) AS loans_using_it
  FROM activity a
 WHERE a.activity_id = (SELECT activity_id FROM loan WHERE loan_id = 657106);
DELETE FROM activity
 WHERE activity_id = (SELECT activity_id FROM loan WHERE loan_id = 657106);
SELECT loan_id, activity_id FROM loan WHERE loan_id = 657106;
SELECT COUNT(*) AS loans_with_null_activity FROM loan WHERE activity_id IS NULL;
ROLLBACK;
SELECT COUNT(*) AS loans_with_null_activity_after_rollback FROM loan WHERE activity_id IS NULL;

-- C. NO ACTION: the delete is rejected while children exist. Each expects ORA-02292.
DELETE FROM branch WHERE branch_code = 161;                -- FK_LOAN_BRANCH
DELETE FROM sector WHERE sector_name = (SELECT sector_name FROM sector FETCH FIRST 1 ROW ONLY);  -- FK_ACTIVITY_SECTOR
DELETE FROM member WHERE member_code = 'M0000001';         -- FK_LOAN_BORROWER_MEMBER
ROLLBACK;
