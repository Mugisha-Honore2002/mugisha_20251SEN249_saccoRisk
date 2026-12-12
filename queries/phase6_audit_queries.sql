-- Name: Mugisha Honore
-- Student ID: 20251SEN249
-- Group: B
-- Project: SACCO Micro-Loan Repayment and Arrears Early-Warning Monitor
-- Phase VI: audit log queries. RUN AS mugisha_admin or auditor_bob (SQL Developer).
-- Q1. Every recent attempt, allowed or denied, with the user's name.
SELECT log_id, db_user, TO_CHAR(action_time, 'YYYY-MM-DD HH24:MI:SS') AS action_time,
       table_name, operation, result, reason, rows_affected, check_date
  FROM mugisha_admin.audit_log
 ORDER BY log_id DESC
 FETCH FIRST 30 ROWS ONLY;

-- Q2. Denied attempts per user per day.
SELECT db_user, TRUNC(action_time) AS day, COUNT(*) AS denied_attempts
  FROM mugisha_admin.audit_log
 WHERE result = 'DENIED'
 GROUP BY db_user, TRUNC(action_time)
 ORDER BY day DESC, denied_attempts DESC;

-- Q3. Totals by result, table and operation.
SELECT result, table_name, operation, COUNT(*) AS attempts
  FROM mugisha_admin.audit_log
 GROUP BY result, table_name, operation
 ORDER BY result, table_name, operation;

-- Q4. Why attempts were denied (weekday or holiday).
SELECT reason, COUNT(*) AS denied_attempts
  FROM mugisha_admin.audit_log WHERE result = 'DENIED' GROUP BY reason;
