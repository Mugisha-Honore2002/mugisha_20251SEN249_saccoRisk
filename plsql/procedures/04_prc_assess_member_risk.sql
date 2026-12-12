-- Name: Mugisha Honore
-- Student ID: 20251SEN249
-- Group: B
-- Project: SACCO Micro-Loan Repayment and Arrears Early-Warning Monitor
-- Phase V, procedure 4: calculate and store the risk score and band of one member.
-- Bands (limits in app_config): LOW below RISK_MEDIUM, MEDIUM below RISK_HIGH, otherwise HIGH.
-- Does NOT commit: the caller decides. RUN AS: mugisha_admin (F5).
-- Errors: ORA-20006 member not found, ORA-20007 bad setting, ORA-20009 anything else (nothing saved).

CREATE OR REPLACE PROCEDURE prc_assess_member_risk (
  p_member_id IN member.member_id%TYPE,
  p_as_of     IN DATE DEFAULT NULL
) IS
  v_score   NUMBER;
  v_band    risk_assessment.risk_band%TYPE;
  v_medium  NUMBER;
  v_high    NUMBER;
BEGIN
  SAVEPOINT sp_assess_risk;
  v_score  := fnc_calc_risk_score(p_member_id, p_as_of);
  v_medium := TO_NUMBER(fnc_get_config('RISK_MEDIUM'));
  v_high   := TO_NUMBER(fnc_get_config('RISK_HIGH'));
  v_band   := CASE WHEN v_score >= v_high THEN 'HIGH'
                   WHEN v_score >= v_medium THEN 'MEDIUM'
                   ELSE 'LOW' END;
  INSERT INTO risk_assessment (member_id, risk_score, risk_band)
  VALUES (p_member_id, v_score, v_band);
EXCEPTION
  WHEN OTHERS THEN
    ROLLBACK TO sp_assess_risk;
    IF SQLCODE BETWEEN -20999 AND -20000 THEN
      RAISE;
    END IF;
    RAISE_APPLICATION_ERROR(pkg_sacco_loans.k_err_failed,
      'The risk assessment of member ' || p_member_id || ' could not be saved. Oracle said: ' || SQLERRM);
END prc_assess_member_risk;
/
