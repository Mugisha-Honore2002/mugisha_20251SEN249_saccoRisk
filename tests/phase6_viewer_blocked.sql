-- Name: Mugisha Honore
-- Student ID: 20251SEN249
-- Group: B
-- Project: SACCO Micro-Loan Repayment and Arrears Early-Warning Monitor
-- Phase VI test, RUN AS viewer_carol on b_20251sen249_mugisha_sacco_db.
-- Expected: she can read the three views and run the safe search, and nothing else (ORA-00942 / ORA-01031).

SET SERVEROUTPUT ON

DECLARE
  PROCEDURE attempt (p_label IN VARCHAR2, p_sql IN VARCHAR2) IS
  BEGIN
    EXECUTE IMMEDIATE p_sql;
    DBMS_OUTPUT.PUT_LINE(RPAD(p_label, 26) || '-> ALLOWED');
  EXCEPTION
    WHEN OTHERS THEN
      DBMS_OUTPUT.PUT_LINE(RPAD(p_label, 26) || '-> ' || SUBSTR(SQLERRM, 1, 200));
  END attempt;
BEGIN
  DBMS_OUTPUT.PUT_LINE('User: ' || SYS_CONTEXT('USERENV', 'SESSION_USER'));
  attempt('SELECT vw_loan_report',  'SELECT COUNT(*) FROM mugisha_admin.vw_loan_report');
  attempt('INSERT INTO loan',       'INSERT INTO mugisha_admin.loan (loan_id) VALUES (1)');
  attempt('UPDATE loan',            'UPDATE mugisha_admin.loan SET status = ''CLOSED''');
  attempt('DELETE FROM member',     'DELETE FROM mugisha_admin.member');
  attempt('SELECT audit_log',       'SELECT COUNT(*) FROM mugisha_admin.audit_log');
  attempt('UPDATE vw_member_safe',  'UPDATE mugisha_admin.vw_member_safe SET gender = ''unknown''');
  ROLLBACK;
END;
/
