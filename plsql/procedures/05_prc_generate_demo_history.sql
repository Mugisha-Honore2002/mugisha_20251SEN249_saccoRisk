-- Name: Mugisha Honore
-- Student ID: 20251SEN249
-- Group: B
-- Project: SACCO Micro-Loan Repayment and Arrears Early-Warning Monitor
-- Phase V, procedure 5: build the demonstration data for the earliest-posted loans: schedules, guarantors
-- and a payment history. ALL OF IT IS SYNTHETIC: Kiva has no repayment data. The rules are fixed formulas,
-- so the result can be repeated. Loans that already have a schedule are skipped.
--   Behaviour by loan_id MOD 10:  0-6 pay 0-2 days after the due date; 7 pays every 2nd instalment 35 days
--   late; 8 pays the first two instalments, then stops; 9 pays half of every instalment.
--   About 40% of loans get a guarantor (a different member) covering half the loan.
-- Payments go through prc_record_repayment, so every rule of that procedure applies.
-- One transaction: any failure undoes everything. Does NOT commit. RUN AS: mugisha_admin (F5).

CREATE OR REPLACE PROCEDURE prc_generate_demo_history (
  p_loan_count IN  NUMBER DEFAULT NULL,
  o_loans      OUT NUMBER,
  o_payments   OUT NUMBER
) IS
  v_count       NUMBER;
  v_as_of       DATE;
  v_max_member  member.member_id%TYPE;
  v_guarantor   member.member_id%TYPE;
  v_ok          PLS_INTEGER;
  v_has         PLS_INTEGER;
  v_class       PLS_INTEGER;
  v_amount      NUMBER;
  v_pay_date    DATE;

  CURSOR c_loans (cp_count NUMBER) IS
    SELECT loan_id, loan_amount
      FROM (SELECT loan_id, loan_amount,
                   ROW_NUMBER() OVER (ORDER BY posted_at, loan_id) AS rn
              FROM loan)
     WHERE rn <= cp_count;
BEGIN
  SAVEPOINT sp_demo_history;
  o_loans    := 0;
  o_payments := 0;
  v_count := NVL(p_loan_count, TO_NUMBER(fnc_get_config('DEMO_LOAN_COUNT')));
  v_as_of := TRUNC(TO_DATE(fnc_get_config('REPORTING_DATE'), pkg_sacco_loans.k_date_format));
  SELECT MAX(member_id) INTO v_max_member FROM member;

  FOR r IN c_loans(v_count) LOOP
    SELECT COUNT(*) INTO v_has FROM repayment_schedule WHERE loan_id = r.loan_id;
    IF v_has = 0 THEN
      prc_generate_schedule(r.loan_id);
      o_loans := o_loans + 1;

      IF MOD(r.loan_id, 5) < 2 THEN
        v_guarantor := MOD(r.loan_id * 7919, v_max_member) + 1;
        SELECT COUNT(*) INTO v_ok
          FROM member m
         WHERE m.member_id = v_guarantor
           AND NOT EXISTS (SELECT 1 FROM loan_borrower lb
                            WHERE lb.loan_id = r.loan_id AND lb.member_id = m.member_id);
        IF v_ok = 1 THEN
          INSERT INTO guarantor (loan_id, member_id, amount_guaranteed)
          VALUES (r.loan_id, v_guarantor, ROUND(r.loan_amount / 2, 2));
        END IF;
      END IF;

      v_class := MOD(r.loan_id, 10);
      FOR s IN (SELECT schedule_id, installment_no, due_date, amount_due
                  FROM repayment_schedule
                 WHERE loan_id = r.loan_id AND due_date <= v_as_of
                 ORDER BY installment_no) LOOP
        v_amount   := s.amount_due;
        v_pay_date := NULL;
        IF v_class <= 6 THEN
          v_pay_date := s.due_date + MOD(s.installment_no, 3);
        ELSIF v_class = 7 THEN
          v_pay_date := s.due_date + CASE WHEN MOD(s.installment_no, 2) = 0 THEN 35 ELSE 1 END;
        ELSIF v_class = 8 THEN
          IF s.installment_no <= 2 THEN
            v_pay_date := s.due_date;
          END IF;
        ELSE
          v_pay_date := s.due_date;
          v_amount   := ROUND(s.amount_due / 2, 2);
        END IF;

        IF v_pay_date IS NOT NULL AND v_pay_date <= v_as_of THEN
          prc_record_repayment(s.schedule_id, v_amount, v_pay_date);
          o_payments := o_payments + 1;
        END IF;
      END LOOP;
    END IF;
  END LOOP;
EXCEPTION
  WHEN OTHERS THEN
    ROLLBACK TO sp_demo_history;
    IF SQLCODE BETWEEN -20999 AND -20000 THEN
      RAISE;
    END IF;
    RAISE_APPLICATION_ERROR(pkg_sacco_loans.k_err_failed,
      'The demonstration history could not be built; nothing was changed. Oracle said: ' || SQLERRM);
END prc_generate_demo_history;
/
