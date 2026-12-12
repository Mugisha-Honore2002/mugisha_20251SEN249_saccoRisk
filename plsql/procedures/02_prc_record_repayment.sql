-- Name: Mugisha Honore
-- Student ID: 20251SEN249
-- Group: B
-- Project: SACCO Micro-Loan Repayment and Arrears Early-Warning Monitor
-- Phase V, procedure 2: record a payment against one instalment and update its status.
-- One unit: the payment row, the instalment status and, when every instalment is paid, the loan status.
-- Does NOT commit: the caller decides. RUN AS: mugisha_admin (F5).
-- Errors: ORA-20003 instalment not found, ORA-20004 amount not positive, ORA-20005 more than is due,
--         ORA-20008 instalment already paid, ORA-20009 anything else (nothing saved).

CREATE OR REPLACE PROCEDURE prc_record_repayment (
  p_schedule_id IN repayment_schedule.schedule_id%TYPE,
  p_amount      IN repayment.amount_paid%TYPE,
  p_paid_date   IN DATE DEFAULT NULL
) IS
  v_due        repayment_schedule.amount_due%TYPE;
  v_loan       repayment_schedule.loan_id%TYPE;
  v_paid       NUMBER;
  v_remaining  NUMBER;
  v_open       PLS_INTEGER;
BEGIN
  SAVEPOINT sp_record_repayment;

  IF p_amount IS NULL OR p_amount <= 0 THEN
    RAISE_APPLICATION_ERROR(pkg_sacco_loans.k_err_bad_amount, 'A payment must be greater than zero');
  END IF;

  BEGIN
    -- Lock the instalment so two payments cannot be applied at the same time
    SELECT amount_due, loan_id INTO v_due, v_loan
      FROM repayment_schedule
     WHERE schedule_id = p_schedule_id
       FOR UPDATE;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      RAISE_APPLICATION_ERROR(pkg_sacco_loans.k_err_schedule_missing, 'Instalment not found: ' || p_schedule_id);
  END;

  SELECT NVL(SUM(amount_paid), 0) INTO v_paid FROM repayment WHERE schedule_id = p_schedule_id;
  v_remaining := v_due - v_paid;

  IF v_remaining <= 0 THEN
    RAISE_APPLICATION_ERROR(pkg_sacco_loans.k_err_already_paid, 'Instalment ' || p_schedule_id || ' is already paid');
  END IF;
  IF p_amount > v_remaining THEN
    RAISE_APPLICATION_ERROR(pkg_sacco_loans.k_err_overpayment,
      'Payment of ' || p_amount || ' is more than the ' || v_remaining || ' still due on instalment ' || p_schedule_id);
  END IF;

  INSERT INTO repayment (schedule_id, paid_date, amount_paid)
  VALUES (p_schedule_id, NVL(TRUNC(p_paid_date), TRUNC(SYSDATE)), p_amount);

  UPDATE repayment_schedule
     SET status = CASE WHEN p_amount = v_remaining THEN 'PAID' ELSE 'PARTIAL' END
   WHERE schedule_id = p_schedule_id;

  SELECT COUNT(*) INTO v_open FROM repayment_schedule WHERE loan_id = v_loan AND status <> 'PAID';
  IF v_open = 0 THEN
    UPDATE loan SET status = 'CLOSED' WHERE loan_id = v_loan;
  END IF;
EXCEPTION
  WHEN OTHERS THEN
    ROLLBACK TO sp_record_repayment;
    IF SQLCODE BETWEEN -20999 AND -20000 THEN
      RAISE;
    END IF;
    RAISE_APPLICATION_ERROR(pkg_sacco_loans.k_err_failed,
      'The payment on instalment ' || p_schedule_id || ' could not be saved; nothing was changed. Oracle said: ' || SQLERRM);
END prc_record_repayment;
/
