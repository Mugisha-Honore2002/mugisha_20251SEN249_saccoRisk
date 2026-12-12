-- Name: Mugisha Honore
-- Student ID: 20251SEN249
-- Group: B
-- Project: SACCO Micro-Loan Repayment and Arrears Early-Warning Monitor
-- Phase V tests: every subprogram, with the expected and the actual result recorded in tst_results.
-- RUN AS: mugisha_admin on b_20251sen249_mugisha_sacco_db (SQL Developer, F5), AFTER plsql/06_build_demo_data.sql.
-- Every test block ends with ROLLBACK, so the business data is not changed. The log rows are written by an
-- autonomous transaction, so they survive the rollbacks.
-- Test loans are picked from loans OUTSIDE the demonstration subset (they have no schedule yet).

SET SERVEROUTPUT ON
ALTER SESSION SET NLS_NUMERIC_CHARACTERS = '.,';

BEGIN
  EXECUTE IMMEDIATE 'CREATE TABLE tst_results (
    test_id      VARCHAR2(10),
    description  VARCHAR2(200),
    expected     VARCHAR2(200),
    actual       VARCHAR2(500),
    result       VARCHAR2(4),
    run_at       DATE DEFAULT SYSDATE) TABLESPACE sacco_data';
EXCEPTION
  WHEN OTHERS THEN
    IF SQLCODE != -955 THEN RAISE; END IF;
END;
/
DELETE FROM tst_results;
COMMIT;

CREATE OR REPLACE PROCEDURE tst_record (
  p_id IN VARCHAR2, p_desc IN VARCHAR2, p_expected IN VARCHAR2, p_actual IN VARCHAR2
) IS
  PRAGMA AUTONOMOUS_TRANSACTION;
BEGIN
  INSERT INTO tst_results (test_id, description, expected, actual, result)
  VALUES (p_id, p_desc, p_expected, SUBSTR(p_actual, 1, 500),
          CASE WHEN p_expected = p_actual THEN 'PASS' ELSE 'FAIL' END);
  COMMIT;
END tst_record;
/

-- T01-T02: monthly loan, normal input
DECLARE
  v_loan   loan.loan_id%TYPE;
  v_term   loan.term_months%TYPE;
  v_cnt    NUMBER;
  v_sum    NUMBER;
BEGIN
  SELECT MIN(l.loan_id) INTO v_loan FROM loan l JOIN loan_product p ON p.product_id = l.product_id
   WHERE p.repayment_interval = 'monthly'
     AND NOT EXISTS (SELECT 1 FROM repayment_schedule rs WHERE rs.loan_id = l.loan_id);
  SELECT term_months INTO v_term FROM loan WHERE loan_id = v_loan;
  prc_generate_schedule(v_loan);
  SELECT COUNT(*), SUM(amount_due) INTO v_cnt, v_sum FROM repayment_schedule WHERE loan_id = v_loan;
  tst_record('T01', 'Monthly loan: one instalment per month of the term', TO_CHAR(v_term), TO_CHAR(v_cnt));
  tst_record('T02', 'Instalments add up exactly to the total payable', TO_CHAR(fnc_total_payable(v_loan)), TO_CHAR(v_sum));
  ROLLBACK;
END;
/

-- T03-T04: bullet loan, edge case (single instalment at the end of the term)
DECLARE
  v_loan   loan.loan_id%TYPE;
  v_expect VARCHAR2(10);
  v_cnt    NUMBER;
  v_due    VARCHAR2(10);
BEGIN
  SELECT MIN(l.loan_id) INTO v_loan FROM loan l JOIN loan_product p ON p.product_id = l.product_id
   WHERE p.repayment_interval = 'bullet'
     AND NOT EXISTS (SELECT 1 FROM repayment_schedule rs WHERE rs.loan_id = l.loan_id);
  SELECT TO_CHAR(ADD_MONTHS(TRUNC(NVL(disbursed_at, posted_at)), term_months), 'YYYY-MM-DD')
    INTO v_expect FROM loan WHERE loan_id = v_loan;
  prc_generate_schedule(v_loan);
  SELECT COUNT(*), TO_CHAR(MAX(due_date), 'YYYY-MM-DD') INTO v_cnt, v_due FROM repayment_schedule WHERE loan_id = v_loan;
  tst_record('T03', 'Bullet loan: exactly one instalment', '1', TO_CHAR(v_cnt));
  tst_record('T04', 'Bullet loan: due at the end of the term', v_expect, v_due);
  ROLLBACK;
END;
/

-- T05-T08: payments on a generated schedule (normal, boundary, invalid)
DECLARE
  v_loan    loan.loan_id%TYPE;
  v_sched   repayment_schedule.schedule_id%TYPE;
  v_due     repayment_schedule.amount_due%TYPE;
  v_status  repayment_schedule.status%TYPE;
  v_actual  VARCHAR2(100);
BEGIN
  SELECT MIN(l.loan_id) INTO v_loan FROM loan l JOIN loan_product p ON p.product_id = l.product_id
   WHERE p.repayment_interval = 'monthly'
     AND NOT EXISTS (SELECT 1 FROM repayment_schedule rs WHERE rs.loan_id = l.loan_id);
  prc_generate_schedule(v_loan);
  SELECT schedule_id, amount_due INTO v_sched, v_due FROM repayment_schedule WHERE loan_id = v_loan AND installment_no = 1;

  -- T05 normal: pay in full
  prc_record_repayment(v_sched, v_due, DATE '2014-02-01');
  SELECT status INTO v_status FROM repayment_schedule WHERE schedule_id = v_sched;
  tst_record('T05', 'Full payment sets the instalment to PAID', 'PAID', v_status);

  -- T06 boundary: 0.01 short is PARTIAL, then the last 0.01 makes it PAID
  SELECT schedule_id, amount_due INTO v_sched, v_due FROM repayment_schedule WHERE loan_id = v_loan AND installment_no = 2;
  prc_record_repayment(v_sched, v_due - 0.01, DATE '2014-03-01');
  SELECT status INTO v_status FROM repayment_schedule WHERE schedule_id = v_sched;
  tst_record('T06a', 'Payment 0.01 short sets the instalment to PARTIAL', 'PARTIAL', v_status);
  prc_record_repayment(v_sched, 0.01, DATE '2014-03-02');
  SELECT status INTO v_status FROM repayment_schedule WHERE schedule_id = v_sched;
  tst_record('T06b', 'Paying the last 0.01 sets the instalment to PAID', 'PAID', v_status);

  -- T07 invalid: more than is due
  SELECT schedule_id, amount_due INTO v_sched, v_due FROM repayment_schedule WHERE loan_id = v_loan AND installment_no = 3;
  BEGIN
    prc_record_repayment(v_sched, v_due + 1, DATE '2014-04-01');
    v_actual := 'no error';
  EXCEPTION WHEN OTHERS THEN v_actual := TO_CHAR(SQLCODE);
  END;
  tst_record('T07', 'Overpayment is rejected', '-20005', v_actual);

  -- T08 invalid: zero amount
  BEGIN
    prc_record_repayment(v_sched, 0, DATE '2014-04-01');
    v_actual := 'no error';
  EXCEPTION WHEN OTHERS THEN v_actual := TO_CHAR(SQLCODE);
  END;
  tst_record('T08', 'A payment of zero is rejected', '-20004', v_actual);
  ROLLBACK;
END;
/

-- T09-T11, T16-T17: invalid inputs of other subprograms
DECLARE
  v_loan    loan.loan_id%TYPE;
  v_actual  VARCHAR2(100);
  v_score   NUMBER;
BEGIN
  BEGIN prc_record_repayment(-1, 10, DATE '2014-04-01'); v_actual := 'no error';
  EXCEPTION WHEN OTHERS THEN v_actual := TO_CHAR(SQLCODE); END;
  tst_record('T09', 'Payment on an unknown instalment is rejected', '-20003', v_actual);

  BEGIN prc_generate_schedule(-1); v_actual := 'no error';
  EXCEPTION WHEN OTHERS THEN v_actual := TO_CHAR(SQLCODE); END;
  tst_record('T10', 'Schedule for an unknown loan is rejected', '-20001', v_actual);

  SELECT MIN(loan_id) INTO v_loan FROM repayment_schedule;
  BEGIN prc_generate_schedule(v_loan); v_actual := 'no error';
  EXCEPTION WHEN OTHERS THEN v_actual := TO_CHAR(SQLCODE); END;
  tst_record('T11', 'A second schedule for the same loan is rejected', '-20002', v_actual);

  BEGIN v_score := fnc_calc_risk_score(-1); v_actual := 'no error';
  EXCEPTION WHEN OTHERS THEN v_actual := TO_CHAR(SQLCODE); END;
  tst_record('T12', 'Risk score of an unknown member is rejected', '-20006', v_actual);

  BEGIN v_actual := fnc_get_config('NO_SUCH_KEY');
  EXCEPTION WHEN OTHERS THEN v_actual := TO_CHAR(SQLCODE); END;
  tst_record('T13', 'A missing setting is reported', '-20007', v_actual);
  ROLLBACK;
END;
/

-- T14: bullet loan paid in full closes the loan
DECLARE
  v_loan    loan.loan_id%TYPE;
  v_sched   repayment_schedule.schedule_id%TYPE;
  v_due     repayment_schedule.amount_due%TYPE;
  v_status  loan.status%TYPE;
BEGIN
  SELECT MIN(l.loan_id) INTO v_loan FROM loan l JOIN loan_product p ON p.product_id = l.product_id
   WHERE p.repayment_interval = 'bullet'
     AND NOT EXISTS (SELECT 1 FROM repayment_schedule rs WHERE rs.loan_id = l.loan_id);
  prc_generate_schedule(v_loan);
  SELECT schedule_id, amount_due INTO v_sched, v_due FROM repayment_schedule WHERE loan_id = v_loan;
  prc_record_repayment(v_sched, v_due, DATE '2014-09-01');
  SELECT status INTO v_status FROM loan WHERE loan_id = v_loan;
  tst_record('T14', 'Paying the only instalment closes the loan', 'CLOSED', v_status);
  ROLLBACK;
END;
/

-- T15-T16: days past due on the boundary (due date and the day after) and PAR groups on every limit
DECLARE
  v_loan   loan.loan_id%TYPE;
  v_sched  repayment_schedule.schedule_id%TYPE;
  v_due    DATE;
BEGIN
  SELECT MIN(l.loan_id) INTO v_loan FROM loan l JOIN loan_product p ON p.product_id = l.product_id
   WHERE p.repayment_interval = 'monthly'
     AND NOT EXISTS (SELECT 1 FROM repayment_schedule rs WHERE rs.loan_id = l.loan_id);
  prc_generate_schedule(v_loan);
  SELECT schedule_id, due_date INTO v_sched, v_due FROM repayment_schedule WHERE loan_id = v_loan AND installment_no = 1;
  tst_record('T15a', 'Days past due on the due date itself', '0', TO_CHAR(fnc_days_past_due(v_sched, v_due)));
  tst_record('T15b', 'Days past due the day after the due date', '1', TO_CHAR(fnc_days_past_due(v_sched, v_due + 1)));
  tst_record('T15c', 'Days past due 45 days after the due date', '45', TO_CHAR(fnc_days_past_due(v_sched, v_due + 45)));
  tst_record('T16', 'PAR group at 29, 30, 59, 60, 89 and 90 days', '0,30,30,60,60,90',
             fnc_par_bucket(29) || ',' || fnc_par_bucket(30) || ',' || fnc_par_bucket(59) || ',' ||
             fnc_par_bucket(60) || ',' || fnc_par_bucket(89) || ',' || fnc_par_bucket(90));
  ROLLBACK;
END;
/

-- T17: a failure part-way leaves NOTHING behind. A tiny loan gets 11 instalments of 0.01, and the
-- 12th would be negative, which the check constraint refuses.
DECLARE
  v_actual  VARCHAR2(100);
  v_cnt     NUMBER;
BEGIN
  INSERT INTO loan (loan_id, branch_id, product_id, activity_id, loan_amount, funded_amount, currency_code, term_months, posted_at)
  SELECT 999999001, l.branch_id, l.product_id, l.activity_id, 0.07, 0.07, l.currency_code, 12, l.posted_at
    FROM loan l JOIN loan_product p ON p.product_id = l.product_id
   WHERE p.repayment_interval = 'irregular' AND ROWNUM = 1;
  BEGIN prc_generate_schedule(999999001); v_actual := 'no error';
  EXCEPTION WHEN OTHERS THEN v_actual := TO_CHAR(SQLCODE); END;
  SELECT COUNT(*) INTO v_cnt FROM repayment_schedule WHERE loan_id = 999999001;
  tst_record('T17a', 'A failure part-way is reported as ORA-20009', '-20009', v_actual);
  tst_record('T17b', 'A failure part-way leaves no instalment behind', '0', TO_CHAR(v_cnt));
  ROLLBACK;
END;
/

-- T18-T20: results of the demonstration data and the daily cycle
DECLARE
  v_member  member.member_id%TYPE;
  v_score   NUMBER;
  v_cnt     NUMBER;
BEGIN
  SELECT MIN(lb.member_id) INTO v_member FROM loan_borrower lb JOIN repayment_schedule rs ON rs.loan_id = lb.loan_id;
  v_score := fnc_calc_risk_score(v_member);
  tst_record('T18', 'Risk score of a member with history is between 0 and 100',
             'in range', CASE WHEN v_score BETWEEN 0 AND 100 THEN 'in range' ELSE 'out of range' END);

  SELECT COUNT(*) INTO v_cnt FROM arrears_alert WHERE resolved = 'N';
  tst_record('T19', 'The daily cycle raised open arrears alerts', 'yes', CASE WHEN v_cnt > 0 THEN 'yes' ELSE 'no' END);

  SELECT COUNT(*) INTO v_cnt FROM arrears_alert aa
   WHERE aa.resolved = 'N' AND aa.loan_id NOT IN (SELECT loan_id FROM loan WHERE status IN ('IN_ARREARS', 'DEFAULTED'));
  tst_record('T20', 'Every loan with an open alert is IN_ARREARS or DEFAULTED', '0', TO_CHAR(v_cnt));
END;
/

-- RESULT (screenshot): expected against actual
SELECT test_id, description, expected, actual, result FROM tst_results ORDER BY test_id;
SELECT result, COUNT(*) AS tests FROM tst_results GROUP BY result;
