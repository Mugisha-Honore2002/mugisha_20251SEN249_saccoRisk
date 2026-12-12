-- Name: Mugisha Honore
-- Student ID: 20251SEN249
-- Group: B
-- Project: SACCO Micro-Loan Repayment and Arrears Early-Warning Monitor
-- Phase VI test, RUN AS auditor_bob on b_20251sen249_mugisha_sacco_db.
-- Expected: reading the audit log works; changing business data or the audit log is refused (ORA-00942).

SET SERVEROUTPUT ON

DECLARE
  PROCEDURE attempt (p_label IN VARCHAR2, p_sql IN VARCHAR2) IS
    v_n NUMBER;
  BEGIN
    EXECUTE IMMEDIATE p_sql;
    DBMS_OUTPUT.PUT_LINE(RPAD(p_label, 24) || '-> ALLOWED');
  EXCEPTION
    WHEN OTHERS THEN
      DBMS_OUTPUT.PUT_LINE(RPAD(p_label, 24) || '-> ' || SUBSTR(SQLERRM, 1, 200));
  END attempt;
BEGIN
  DBMS_OUTPUT.PUT_LINE('User: ' || SYS_CONTEXT('USERENV', 'SESSION_USER'));
  attempt('SELECT audit_log',  'SELECT COUNT(*) FROM mugisha_admin.audit_log');
  attempt('DELETE audit_log',  'DELETE FROM mugisha_admin.audit_log');
  attempt('INSERT member',     'INSERT INTO mugisha_admin.member (member_code, join_date) VALUES (''X'', SYSDATE)');
  attempt('SELECT loan',       'SELECT COUNT(*) FROM mugisha_admin.loan');
  ROLLBACK;
END;
/
SELECT COUNT(*) AS audit_rows_visible FROM mugisha_admin.audit_log;
