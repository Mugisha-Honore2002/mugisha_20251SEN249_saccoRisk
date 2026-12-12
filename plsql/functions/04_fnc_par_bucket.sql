-- Name: Mugisha Honore
-- Student ID: 20251SEN249
-- Group: B
-- Project: SACCO Micro-Loan Repayment and Arrears Early-Warning Monitor
-- Phase V, function 4: PAR group of a delay: 0 (below PAR30), 30, 60 or 90.
-- Called by: prc_flag_arrears and the tests. RUN AS: mugisha_admin (F5).
-- The limits come from app_config (PAR_LOW, PAR_MID, PAR_HIGH). Errors: a setting that is not a number -> ORA-20007.

CREATE OR REPLACE FUNCTION fnc_par_bucket (
  p_days IN NUMBER
) RETURN NUMBER
IS
  v_low  NUMBER;
  v_mid  NUMBER;
  v_high NUMBER;
BEGIN
  IF p_days IS NULL THEN
    RETURN 0;
  END IF;
  v_low  := TO_NUMBER(fnc_get_config('PAR_LOW'));
  v_mid  := TO_NUMBER(fnc_get_config('PAR_MID'));
  v_high := TO_NUMBER(fnc_get_config('PAR_HIGH'));
  IF p_days >= v_high THEN RETURN v_high;
  ELSIF p_days >= v_mid THEN RETURN v_mid;
  ELSIF p_days >= v_low THEN RETURN v_low;
  END IF;
  RETURN 0;
EXCEPTION
  WHEN VALUE_ERROR OR INVALID_NUMBER THEN
    RAISE_APPLICATION_ERROR(pkg_sacco_loans.k_err_config, 'A PAR setting in app_config is not a number');
END fnc_par_bucket;
/
