-- Name: Mugisha Honore
-- Student ID: 20251SEN249
-- Group: B
-- Project: SACCO Micro-Loan Repayment and Arrears Early-Warning Monitor
-- Phase V, function 3: days an instalment is overdue on a given date (0 if paid or not yet due).
-- Called by: fnc_calc_risk_score, the analytics queries and the tests. RUN AS: mugisha_admin (F5).
-- p_as_of defaults to the REPORTING_DATE setting. Errors: unknown instalment -> ORA-20003.

CREATE OR REPLACE FUNCTION fnc_days_past_due (
  p_schedule_id IN repayment_schedule.schedule_id%TYPE,
  p_as_of       IN DATE DEFAULT NULL
) RETURN NUMBER
IS
  v_due       repayment_schedule.due_date%TYPE;
  v_remaining NUMBER;
  v_as_of     DATE;
BEGIN
  SELECT rs.due_date,
         rs.amount_due - NVL((SELECT SUM(r.amount_paid) FROM repayment r WHERE r.schedule_id = rs.schedule_id), 0)
    INTO v_due, v_remaining
    FROM repayment_schedule rs
   WHERE rs.schedule_id = p_schedule_id;

  IF v_remaining <= 0 THEN
    RETURN 0;
  END IF;
  v_as_of := TRUNC(NVL(p_as_of, TO_DATE(fnc_get_config('REPORTING_DATE'), pkg_sacco_loans.k_date_format)));
  RETURN GREATEST(0, v_as_of - v_due);
EXCEPTION
  WHEN NO_DATA_FOUND THEN
    RAISE_APPLICATION_ERROR(pkg_sacco_loans.k_err_schedule_missing, 'Instalment not found: ' || p_schedule_id);
END fnc_days_past_due;
/
