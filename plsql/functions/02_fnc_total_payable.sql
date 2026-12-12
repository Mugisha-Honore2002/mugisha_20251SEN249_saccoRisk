-- Name: Mugisha Honore
-- Student ID: 20251SEN249
-- Group: B
-- Project: SACCO Micro-Loan Repayment and Arrears Early-Warning Monitor
-- Phase V, function 2: total to repay on a loan = amount + simple interest for the term.
-- Called by: prc_generate_schedule and the tests. RUN AS: mugisha_admin (F5).
-- Errors: unknown loan -> ORA-20001.

CREATE OR REPLACE FUNCTION fnc_total_payable (
  p_loan_id IN loan.loan_id%TYPE
) RETURN NUMBER
IS
  v_amount loan.loan_amount%TYPE;
  v_term   loan.term_months%TYPE;
  v_rate   loan_product.interest_rate%TYPE;
BEGIN
  SELECT l.loan_amount, l.term_months, p.interest_rate
    INTO v_amount, v_term, v_rate
    FROM loan l JOIN loan_product p ON p.product_id = l.product_id
   WHERE l.loan_id = p_loan_id;
  RETURN ROUND(v_amount * (1 + v_rate / 100 * v_term / 12), 2);
EXCEPTION
  WHEN NO_DATA_FOUND THEN
    RAISE_APPLICATION_ERROR(pkg_sacco_loans.k_err_loan_not_found, 'Loan not found: ' || p_loan_id);
END fnc_total_payable;
/
