-- Name: Mugisha Honore
-- Student ID: 20251SEN249
-- Group: B
-- Project: SACCO Micro-Loan Repayment and Arrears Early-Warning Monitor
-- Phase V: package specification. Run BEFORE the functions and procedures (they use its constants).
-- RUN AS: mugisha_admin (SQL Developer, F5).
-- Public: error codes, the date format, the daily cycle and the PAR ratio.
-- Private (in the body only): the helper that reads the reporting date.

CREATE OR REPLACE PACKAGE pkg_sacco_loans AS
  -- Values used by many subprograms (one place to change them)
  k_date_format          CONSTANT VARCHAR2(10) := 'YYYY-MM-DD';

  -- Application error codes (-20001 to -20999 are reserved for applications)
  k_err_loan_not_found   CONSTANT PLS_INTEGER := -20001;
  k_err_schedule_exists  CONSTANT PLS_INTEGER := -20002;
  k_err_schedule_missing CONSTANT PLS_INTEGER := -20003;
  k_err_bad_amount       CONSTANT PLS_INTEGER := -20004;
  k_err_overpayment      CONSTANT PLS_INTEGER := -20005;
  k_err_member_missing   CONSTANT PLS_INTEGER := -20006;
  k_err_config           CONSTANT PLS_INTEGER := -20007;
  k_err_already_paid     CONSTANT PLS_INTEGER := -20008;
  k_err_failed           CONSTANT PLS_INTEGER := -20009;

  -- Flags overdue loans, scores the members involved and COMMITS. Meant for a nightly job.
  PROCEDURE run_daily_cycle (
    p_as_of              IN  DATE DEFAULT NULL,
    o_loans_in_arrears   OUT NUMBER,
    o_members_assessed   OUT NUMBER
  );

  -- Portfolio at risk: percent of the unpaid balance that sits on loans with an open alert
  -- of at least p_min_days (30, 60 or 90).
  FUNCTION par_ratio (p_min_days IN NUMBER DEFAULT 30) RETURN NUMBER;
END pkg_sacco_loans;
/
