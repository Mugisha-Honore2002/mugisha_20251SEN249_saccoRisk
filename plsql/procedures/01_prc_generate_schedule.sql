-- Name: Mugisha Honore
-- Student ID: 20251SEN249
-- Group: B
-- Project: SACCO Micro-Loan Repayment and Arrears Early-Warning Monitor
-- Phase V, procedure 1: build the instalments of one loan. All instalments or none (SAVEPOINT).
-- Rules: monthly and irregular loans get one equal instalment per month of the term; a bullet loan gets
-- one instalment at the end of the term. The last instalment absorbs the rounding difference.
-- Does NOT commit: the caller decides. RUN AS: mugisha_admin (F5).
-- Errors: ORA-20001 loan not found, ORA-20002 schedule already exists, ORA-20009 anything else (nothing saved).

CREATE OR REPLACE PROCEDURE prc_generate_schedule (
  p_loan_id IN loan.loan_id%TYPE
) IS
  v_term        loan.term_months%TYPE;
  v_interval    loan_product.repayment_interval%TYPE;
  v_start       DATE;
  v_total       NUMBER;
  v_n           PLS_INTEGER;
  v_amount      NUMBER;
  v_this        NUMBER;
  v_sum_so_far  NUMBER := 0;
  v_existing    PLS_INTEGER;
BEGIN
  SAVEPOINT sp_generate_schedule;

  BEGIN
    SELECT l.term_months, p.repayment_interval, TRUNC(NVL(l.disbursed_at, l.posted_at))
      INTO v_term, v_interval, v_start
      FROM loan l JOIN loan_product p ON p.product_id = l.product_id
     WHERE l.loan_id = p_loan_id;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      RAISE_APPLICATION_ERROR(pkg_sacco_loans.k_err_loan_not_found, 'Loan not found: ' || p_loan_id);
  END;

  SELECT COUNT(*) INTO v_existing FROM repayment_schedule WHERE loan_id = p_loan_id;
  IF v_existing > 0 THEN
    RAISE_APPLICATION_ERROR(pkg_sacco_loans.k_err_schedule_exists, 'Loan ' || p_loan_id || ' already has a schedule');
  END IF;

  v_total  := fnc_total_payable(p_loan_id);
  v_n      := CASE WHEN v_interval = 'bullet' THEN 1 ELSE v_term END;
  v_amount := ROUND(v_total / v_n, 2);

  FOR k IN 1 .. v_n LOOP
    IF k < v_n THEN
      v_this := v_amount;
    ELSE
      v_this := ROUND(v_total - v_sum_so_far, 2);
    END IF;
    INSERT INTO repayment_schedule (loan_id, installment_no, due_date, amount_due)
    VALUES (p_loan_id, k, CASE WHEN v_interval = 'bullet' THEN ADD_MONTHS(v_start, v_term) ELSE ADD_MONTHS(v_start, k) END, v_this);
    v_sum_so_far := v_sum_so_far + v_this;
  END LOOP;
EXCEPTION
  WHEN OTHERS THEN
    ROLLBACK TO sp_generate_schedule;
    IF SQLCODE BETWEEN -20999 AND -20000 THEN
      RAISE;
    END IF;
    RAISE_APPLICATION_ERROR(pkg_sacco_loans.k_err_failed,
      'The schedule of loan ' || p_loan_id || ' could not be saved; nothing was changed. Oracle said: ' || SQLERRM);
END prc_generate_schedule;
/
