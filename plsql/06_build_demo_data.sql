-- Name: Mugisha Honore
-- Student ID: 20251SEN249
-- Group: B
-- Project: SACCO Micro-Loan Repayment and Arrears Early-Warning Monitor
-- Phase V: build the demonstration data and run the first daily cycle. Run ONCE, after everything compiled.
-- RUN AS: mugisha_admin (SQL Developer, F5). The data is SYNTHETIC (see prc_generate_demo_history).
-- This script is the outermost caller, so it owns the COMMIT.

SET SERVEROUTPUT ON
ALTER SESSION SET NLS_NUMERIC_CHARACTERS = '.,';

DECLARE
  v_loans     NUMBER;
  v_payments  NUMBER;
  v_alerts    NUMBER;
  v_members   NUMBER;
BEGIN
  prc_generate_demo_history(NULL, v_loans, v_payments);
  COMMIT;
  DBMS_OUTPUT.PUT_LINE('Loans with a new schedule: ' || v_loans || ', payments recorded: ' || v_payments);

  pkg_sacco_loans.run_daily_cycle(NULL, v_alerts, v_members);
  DBMS_OUTPUT.PUT_LINE('Loans in arrears: ' || v_alerts || ', members assessed: ' || v_members);
END;
/

-- Summary (screenshot)
SELECT l.status, COUNT(*) AS loans
  FROM loan l WHERE l.loan_id IN (SELECT loan_id FROM repayment_schedule)
 GROUP BY l.status ORDER BY l.status;

SELECT par_bucket, COUNT(*) AS open_alerts
  FROM arrears_alert WHERE resolved = 'N' GROUP BY par_bucket ORDER BY par_bucket;

SELECT (SELECT COUNT(*) FROM repayment_schedule) AS instalments,
       (SELECT COUNT(*) FROM repayment)          AS payments,
       (SELECT COUNT(*) FROM guarantor)          AS guarantors,
       (SELECT COUNT(*) FROM risk_assessment)    AS assessments,
       pkg_sacco_loans.par_ratio(30)             AS par30_percent,
       pkg_sacco_loans.par_ratio(90)             AS par90_percent
  FROM dual;
