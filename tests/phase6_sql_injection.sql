-- Name: Mugisha Honore
-- Student ID: 20251SEN249
-- Group: B
-- Project: SACCO Micro-Loan Repayment and Arrears Early-Warning Monitor
-- Phase VI test: SQL injection. RUN AS: mugisha_admin (SQL Developer, F5), after plsql/triggers/07_prc_search_loans.sql
-- and after tests/phase5_tests.sql (it creates the tst_record helper and the tst_results table).
-- A deliberately UNSAFE copy (text concatenation) is created only to show the attack working, then dropped.

SET SERVEROUTPUT ON

CREATE OR REPLACE FUNCTION fnc_find_loans_unsafe (p_branch IN VARCHAR2) RETURN NUMBER IS
  v_n NUMBER;
BEGIN
  EXECUTE IMMEDIATE 'SELECT COUNT(*) FROM vw_loan_report WHERE branch_name = ''' || p_branch || '''' INTO v_n;
  RETURN v_n;
END fnc_find_loans_unsafe;
/

DECLARE
  v_attack  CONSTANT VARCHAR2(30) := q'[' OR '1'='1]';
  v_all     NUMBER;
  v_actual  VARCHAR2(200);

  FUNCTION rows_found (p_branch IN VARCHAR2, p_order IN VARCHAR2) RETURN NUMBER IS
    c         SYS_REFCURSOR;
    v_id      NUMBER;
    v_branch  VARCHAR2(100);
    v_amount  NUMBER;
    v_cur     VARCHAR2(3);
    v_date    DATE;
    v_n       NUMBER := 0;
  BEGIN
    prc_search_loans(p_branch, p_order, c);
    LOOP
      FETCH c INTO v_id, v_branch, v_amount, v_cur, v_date;
      EXIT WHEN c%NOTFOUND;
      v_n := v_n + 1;
    END LOOP;
    CLOSE c;
    RETURN v_n;
  END rows_found;
BEGIN
  SELECT COUNT(*) INTO v_all FROM vw_loan_report;

  tst_record('S01', 'Safe search: a normal branch name finds its 45 loans', '45', TO_CHAR(rows_found('Branch 319', 'LOAN_ID')));

  tst_record('S02', 'Safe search: the attack text is treated as a name and finds nothing', '0', TO_CHAR(rows_found(v_attack, 'LOAN_ID')));

  tst_record('S03', 'UNSAFE copy is fooled by the same text and returns EVERY loan (the danger)', TO_CHAR(v_all), TO_CHAR(fnc_find_loans_unsafe(v_attack)));

  BEGIN
    v_actual := TO_CHAR(rows_found('Branch 319', 'loan_id; DROP TABLE loan'));
  EXCEPTION WHEN OTHERS THEN v_actual := TO_CHAR(SQLCODE);
  END;
  tst_record('S04', 'Safe search: a stacked DROP TABLE in the sort column is refused', '-20101', v_actual);

  BEGIN
    v_actual := TO_CHAR(rows_found('Branch 319', 'loan_id,(SELECT 1 FROM dual)'));
  EXCEPTION WHEN OTHERS THEN v_actual := TO_CHAR(SQLCODE);
  END;
  tst_record('S05', 'Safe search: a sub-select in the sort column is refused', '-20101', v_actual);

  SELECT TO_CHAR(COUNT(*)) INTO v_actual FROM user_tables WHERE table_name = 'LOAN';
  tst_record('S06', 'The LOAN table still exists after the attacks', '1', v_actual);
END;
/

DROP FUNCTION fnc_find_loans_unsafe;

-- Result (screenshot)
SELECT test_id, description, expected, actual, result FROM tst_results WHERE test_id LIKE 'S0%' ORDER BY test_id;
