-- Name: Mugisha Honore
-- Student ID: 20251SEN249
-- Group: B
-- Project: SACCO Micro-Loan Repayment and Arrears Early-Warning Monitor
-- Phase V: package body. Run AFTER the functions and procedures (it calls them).
-- RUN AS: mugisha_admin (F5).
-- get_as_of is PRIVATE: callers use the public procedures, which already pick the reporting date.

CREATE OR REPLACE PACKAGE BODY pkg_sacco_loans AS

  -- PRIVATE: the date to use when the caller does not pass one
  FUNCTION get_as_of (p_as_of IN DATE) RETURN DATE IS
  BEGIN
    RETURN TRUNC(NVL(p_as_of, TO_DATE(fnc_get_config('REPORTING_DATE'), k_date_format)));
  END get_as_of;

  PROCEDURE run_daily_cycle (
    p_as_of              IN  DATE,
    o_loans_in_arrears   OUT NUMBER,
    o_members_assessed   OUT NUMBER
  ) IS
    v_as_of    DATE;
    v_flagged  NUMBER;
    CURSOR c_members IS
      SELECT DISTINCT lb.member_id
        FROM arrears_alert aa
        JOIN loan_borrower lb ON lb.loan_id = aa.loan_id
       WHERE aa.resolved = 'N';
  BEGIN
    v_as_of := get_as_of(p_as_of);
    prc_flag_arrears(v_as_of, v_flagged);
    SELECT COUNT(*) INTO o_loans_in_arrears FROM arrears_alert WHERE resolved = 'N';
    o_members_assessed := 0;
    FOR r IN c_members LOOP
      prc_assess_member_risk(r.member_id, v_as_of);
      o_members_assessed := o_members_assessed + 1;
    END LOOP;
    COMMIT;
  EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK;
      IF SQLCODE BETWEEN -20999 AND -20000 THEN
        RAISE;
      END IF;
      RAISE_APPLICATION_ERROR(k_err_failed, 'The daily cycle failed; nothing was saved. Oracle said: ' || SQLERRM);
  END run_daily_cycle;

  FUNCTION par_ratio (p_min_days IN NUMBER) RETURN NUMBER IS
    v_total   NUMBER;
    v_at_risk NUMBER;
  BEGIN
    SELECT NVL(SUM(rs.amount_due - NVL(p.paid, 0)), 0)
      INTO v_total
      FROM repayment_schedule rs
      LEFT JOIN (SELECT schedule_id, SUM(amount_paid) AS paid FROM repayment GROUP BY schedule_id) p
             ON p.schedule_id = rs.schedule_id
     WHERE rs.status <> 'PAID';

    SELECT NVL(SUM(rs.amount_due - NVL(p.paid, 0)), 0)
      INTO v_at_risk
      FROM repayment_schedule rs
      LEFT JOIN (SELECT schedule_id, SUM(amount_paid) AS paid FROM repayment GROUP BY schedule_id) p
             ON p.schedule_id = rs.schedule_id
     WHERE rs.status <> 'PAID'
       AND rs.loan_id IN (SELECT loan_id FROM arrears_alert
                           WHERE resolved = 'N' AND par_bucket >= p_min_days);
    IF v_total = 0 THEN
      RETURN 0;
    END IF;
    RETURN ROUND(100 * v_at_risk / v_total, 2);
  EXCEPTION
    WHEN OTHERS THEN
      RAISE_APPLICATION_ERROR(k_err_failed, 'The PAR ratio could not be calculated. Oracle said: ' || SQLERRM);
  END par_ratio;

END pkg_sacco_loans;
/
