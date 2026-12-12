-- Name: Mugisha Honore
-- Student ID: 20251SEN249
-- Group: B
-- Project: SACCO Micro-Loan Repayment and Arrears Early-Warning Monitor
-- Phase VI test, RUN AS officer_alice (an employee) on b_20251sen249_mugisha_sacco_db.
-- Run it once for each scenario the admin selected with tests/phase6_set_date.sql (weekday, weekend, holiday).
-- Expected: WEEKDAY and HOLIDAY -> every statement is refused with ORA-20100; WEEKEND -> every statement is ALLOWED.
-- Everything is rolled back at the end, so no data is left behind.

SET SERVEROUTPUT ON

DECLARE
  v_sched  NUMBER;

  PROCEDURE attempt (p_label IN VARCHAR2, p_sql IN VARCHAR2) IS
  BEGIN
    EXECUTE IMMEDIATE p_sql;
    DBMS_OUTPUT.PUT_LINE(RPAD(p_label, 26) || '-> ALLOWED');
  EXCEPTION
    WHEN OTHERS THEN
      DBMS_OUTPUT.PUT_LINE(RPAD(p_label, 26) || '-> ' || SUBSTR(SQLERRM, 1, 230));
  END attempt;
BEGIN
  DBMS_OUTPUT.PUT_LINE('User: ' || SYS_CONTEXT('USERENV', 'SESSION_USER'));
  attempt('INSERT member',  'INSERT INTO mugisha_admin.member (member_code, join_date) VALUES (''PH6_TEST'', SYSDATE)');
  attempt('UPDATE member',  'UPDATE mugisha_admin.member SET gender = ''unknown'' WHERE member_code = ''PH6_TEST''');
  attempt('DELETE member',  'DELETE FROM mugisha_admin.member WHERE member_code = ''PH6_TEST''');

  -- A payment through the procedure: the compound trigger on REPAYMENT applies the same rule
  SELECT MIN(schedule_id) INTO v_sched FROM mugisha_admin.repayment_schedule WHERE status = 'OVERDUE';
  attempt('PAY via procedure', 'BEGIN mugisha_admin.prc_record_repayment(' || v_sched || ', 1, SYSDATE); END;');

  -- The employee cannot read or change the audit log
  attempt('SELECT audit_log',  'SELECT COUNT(*) FROM mugisha_admin.audit_log');
  attempt('DELETE audit_log',  'DELETE FROM mugisha_admin.audit_log');
  ROLLBACK;
END;
/
