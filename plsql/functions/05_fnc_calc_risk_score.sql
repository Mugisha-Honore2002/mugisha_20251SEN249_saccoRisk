-- Name: Mugisha Honore
-- Student ID: 20251SEN249
-- Group: B
-- Project: SACCO Micro-Loan Repayment and Arrears Early-Warning Monitor
-- Phase V, function 5: risk score 0-100 of a member (higher = riskier).
-- Called by: prc_assess_member_risk and the tests. RUN AS: mugisha_admin (F5).
-- Score = W_LATE x share of late or unpaid instalments + W_DPD x worst delay (capped at PAR_HIGH days)
--       + W_SIZE x loan size against the product limit + W_COVER x missing guarantor cover.
-- Weights come from app_config. Errors: unknown member -> ORA-20006; anything else -> ORA-20009.

CREATE OR REPLACE FUNCTION fnc_calc_risk_score (
  p_member_id IN member.member_id%TYPE,
  p_as_of     IN DATE DEFAULT NULL
) RETURN NUMBER
IS
  v_as_of      DATE;
  v_exists     PLS_INTEGER;
  v_due_cnt    NUMBER;
  v_late_cnt   NUMBER;
  v_max_dpd    NUMBER;
  v_size       NUMBER;
  v_loan_total NUMBER;
  v_guaranteed NUMBER;
  v_cover      NUMBER;
  v_w_late     NUMBER;
  v_w_dpd      NUMBER;
  v_w_size     NUMBER;
  v_w_cover    NUMBER;
  v_par_high   NUMBER;
  v_score      NUMBER;
BEGIN
  SELECT COUNT(*) INTO v_exists FROM member WHERE member_id = p_member_id;
  IF v_exists = 0 THEN
    RAISE_APPLICATION_ERROR(pkg_sacco_loans.k_err_member_missing, 'Member not found: ' || p_member_id);
  END IF;

  v_as_of    := TRUNC(NVL(p_as_of, TO_DATE(fnc_get_config('REPORTING_DATE'), pkg_sacco_loans.k_date_format)));
  v_w_late   := TO_NUMBER(fnc_get_config('W_LATE'));
  v_w_dpd    := TO_NUMBER(fnc_get_config('W_DPD'));
  v_w_size   := TO_NUMBER(fnc_get_config('W_SIZE'));
  v_w_cover  := TO_NUMBER(fnc_get_config('W_COVER'));
  v_par_high := TO_NUMBER(fnc_get_config('PAR_HIGH'));

  -- Instalments already due, and how many were unpaid or paid late
  SELECT COUNT(*),
         NVL(SUM(CASE WHEN rs.status <> 'PAID' OR NVL(pd.last_paid, rs.due_date) > rs.due_date THEN 1 ELSE 0 END), 0)
    INTO v_due_cnt, v_late_cnt
    FROM loan_borrower lb
    JOIN repayment_schedule rs ON rs.loan_id = lb.loan_id
    LEFT JOIN (SELECT schedule_id, MAX(paid_date) AS last_paid FROM repayment GROUP BY schedule_id) pd
           ON pd.schedule_id = rs.schedule_id
   WHERE lb.member_id = p_member_id AND rs.due_date <= v_as_of;

  -- Worst delay on an unpaid instalment
  SELECT NVL(MAX(fnc_days_past_due(rs.schedule_id, v_as_of)), 0)
    INTO v_max_dpd
    FROM loan_borrower lb JOIN repayment_schedule rs ON rs.loan_id = lb.loan_id
   WHERE lb.member_id = p_member_id AND rs.status <> 'PAID' AND rs.due_date < v_as_of;

  -- Loan size against the product limit
  SELECT NVL(MAX(l.loan_amount / p.max_amount), 0), NVL(SUM(l.loan_amount), 0)
    INTO v_size, v_loan_total
    FROM loan_borrower lb
    JOIN loan l ON l.loan_id = lb.loan_id
    JOIN loan_product p ON p.product_id = l.product_id
   WHERE lb.member_id = p_member_id;

  -- Guarantor cover on the member's loans
  SELECT NVL(SUM(g.amount_guaranteed), 0)
    INTO v_guaranteed
    FROM guarantor g
   WHERE g.loan_id IN (SELECT loan_id FROM loan_borrower WHERE member_id = p_member_id);

  v_cover := CASE WHEN v_loan_total = 0 THEN 0 ELSE LEAST(v_guaranteed / v_loan_total, 1) END;

  v_score := v_w_late * CASE WHEN v_due_cnt = 0 THEN 0 ELSE v_late_cnt / v_due_cnt END
           + v_w_dpd  * LEAST(v_max_dpd / v_par_high, 1)
           + v_w_size * LEAST(v_size, 1)
           + v_w_cover * (1 - v_cover);

  RETURN ROUND(LEAST(GREATEST(v_score, 0), 100), 2);
EXCEPTION
  WHEN OTHERS THEN
    IF SQLCODE BETWEEN -20999 AND -20000 THEN
      RAISE;
    END IF;
    RAISE_APPLICATION_ERROR(pkg_sacco_loans.k_err_failed,
      'Risk score for member ' || p_member_id || ' could not be calculated. Oracle said: ' || SQLERRM);
END fnc_calc_risk_score;
/
