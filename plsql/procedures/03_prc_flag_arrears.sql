-- Name: Mugisha Honore
-- Student ID: 20251SEN249
-- Group: B
-- Project: SACCO Micro-Loan Repayment and Arrears Early-Warning Monitor
-- Phase V, procedure 3: find loans with overdue instalments and raise arrears alerts.
-- Uses an EXPLICIT CURSOR with BULK COLLECT (100 rows per fetch) and FORALL for the loan status update,
-- because it can touch thousands of loans: bulk work needs far fewer switches between SQL and PL/SQL.
-- Rules: an instalment past its due date and not fully paid becomes OVERDUE. A loan whose oldest unpaid
-- instalment is PAR_LOW days late or more gets an open alert (30, 60 or 90) and the status IN_ARREARS,
-- or DEFAULTED from DEFAULT_DAYS. Alerts of loans that caught up are resolved and the loan is ACTIVE again.
-- Does NOT commit: the caller decides. RUN AS: mugisha_admin (F5).
-- Errors: ORA-20007 bad setting, ORA-20009 anything else (nothing saved).

CREATE OR REPLACE PROCEDURE prc_flag_arrears (
  p_as_of    IN  DATE DEFAULT NULL,
  o_flagged  OUT NUMBER
) IS
  TYPE t_num IS TABLE OF NUMBER INDEX BY PLS_INTEGER;
  l_loan_ids      t_num;
  l_dpd           t_num;
  v_as_of         DATE;
  v_par_low       NUMBER;
  v_default_days  NUMBER;
  v_loan          NUMBER;
  v_days          NUMBER;
  v_bucket        NUMBER;

  CURSOR c_arrears (cp_as_of DATE) IS
    SELECT rs.loan_id, MAX(cp_as_of - rs.due_date) AS max_dpd
      FROM repayment_schedule rs
     WHERE rs.status <> 'PAID' AND rs.due_date < cp_as_of
     GROUP BY rs.loan_id;
BEGIN
  SAVEPOINT sp_flag_arrears;
  o_flagged      := 0;
  v_as_of        := TRUNC(NVL(p_as_of, TO_DATE(fnc_get_config('REPORTING_DATE'), pkg_sacco_loans.k_date_format)));
  v_par_low      := TO_NUMBER(fnc_get_config('PAR_LOW'));
  v_default_days := TO_NUMBER(fnc_get_config('DEFAULT_DAYS'));

  -- Unpaid instalments past their due date are overdue (set-based)
  UPDATE repayment_schedule
     SET status = 'OVERDUE'
   WHERE status IN ('PENDING', 'PARTIAL') AND due_date < v_as_of;

  OPEN c_arrears(v_as_of);
  LOOP
    FETCH c_arrears BULK COLLECT INTO l_loan_ids, l_dpd LIMIT 100;
    EXIT WHEN l_loan_ids.COUNT = 0;

    FOR i IN 1 .. l_loan_ids.COUNT LOOP
      v_loan   := l_loan_ids(i);
      v_days   := l_dpd(i);
      v_bucket := fnc_par_bucket(v_days);
      IF v_bucket > 0 THEN
        MERGE INTO arrears_alert a
        USING (SELECT v_loan AS loan_id FROM dual) s
           ON (a.loan_id = s.loan_id AND a.resolved = 'N')
         WHEN MATCHED THEN
           UPDATE SET a.days_overdue = v_days, a.par_bucket = v_bucket
         WHEN NOT MATCHED THEN
           INSERT (loan_id, days_overdue, par_bucket) VALUES (s.loan_id, v_days, v_bucket);
        o_flagged := o_flagged + 1;
      END IF;
    END LOOP;

    -- Bulk update of the loan status for the whole batch
    FORALL i IN 1 .. l_loan_ids.COUNT
      UPDATE loan
         SET status = CASE WHEN l_dpd(i) >= v_default_days THEN 'DEFAULTED'
                           WHEN l_dpd(i) >= v_par_low      THEN 'IN_ARREARS'
                           ELSE status END
       WHERE loan_id = l_loan_ids(i);
  END LOOP;
  CLOSE c_arrears;

  -- Loans that are no longer PAR_LOW days late: resolve the alert and reactivate the loan
  UPDATE arrears_alert
     SET resolved = 'Y'
   WHERE resolved = 'N'
     AND loan_id NOT IN (SELECT rs.loan_id FROM repayment_schedule rs
                          WHERE rs.status <> 'PAID' AND rs.due_date <= v_as_of - v_par_low);
  UPDATE loan
     SET status = 'ACTIVE'
   WHERE status IN ('IN_ARREARS', 'DEFAULTED')
     AND loan_id NOT IN (SELECT rs.loan_id FROM repayment_schedule rs
                          WHERE rs.status <> 'PAID' AND rs.due_date <= v_as_of - v_par_low);
EXCEPTION
  WHEN OTHERS THEN
    IF c_arrears%ISOPEN THEN
      CLOSE c_arrears;
    END IF;
    ROLLBACK TO sp_flag_arrears;
    IF SQLCODE BETWEEN -20999 AND -20000 THEN
      RAISE;
    END IF;
    RAISE_APPLICATION_ERROR(pkg_sacco_loans.k_err_failed,
      'Arrears could not be flagged; nothing was changed. Oracle said: ' || SQLERRM);
END prc_flag_arrears;
/
