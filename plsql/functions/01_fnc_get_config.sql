-- Name: Mugisha Honore
-- Student ID: 20251SEN249
-- Group: B
-- Project: SACCO Micro-Loan Repayment and Arrears Early-Warning Monitor
-- Phase V, function 1: read one setting from app_config.
-- Called by: almost every other subprogram. RUN AS: mugisha_admin (F5).
-- Errors: missing key -> ORA-20007 with the key name.

CREATE OR REPLACE FUNCTION fnc_get_config (
  p_key IN app_config.config_key%TYPE
) RETURN app_config.config_value%TYPE
IS
  v_value app_config.config_value%TYPE;
BEGIN
  SELECT config_value INTO v_value FROM app_config WHERE config_key = p_key;
  RETURN v_value;
EXCEPTION
  WHEN NO_DATA_FOUND THEN
    RAISE_APPLICATION_ERROR(pkg_sacco_loans.k_err_config, 'Missing setting in app_config: ' || p_key);
END fnc_get_config;
/
