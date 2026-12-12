-- Name: Mugisha Honore
-- Student ID: 20251SEN249
-- Group: B
-- Project: SACCO Micro-Loan Repayment and Arrears Early-Warning Monitor
-- Phase V: proof that every object compiled without errors (design question 7).
-- RUN AS: mugisha_admin (SQL Developer, F5). Screenshot the three results.

-- 1. Every PL/SQL object must be VALID
SELECT object_type, object_name, status
  FROM user_objects
 WHERE object_type IN ('FUNCTION', 'PROCEDURE', 'PACKAGE', 'PACKAGE BODY')
 ORDER BY object_type, object_name;

-- 2. Compilation errors: this must return NO ROWS
SELECT name, type, line, position, text FROM user_errors ORDER BY name, type, sequence;

-- 3. Invalid objects in the whole schema: must be 0
SELECT COUNT(*) AS invalid_objects FROM user_objects WHERE status = 'INVALID';
