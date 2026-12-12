-- Name: Mugisha Honore
-- Student ID: 20251SEN249
-- Group: B
-- Project: SACCO Micro-Loan Repayment and Arrears Early-Warning Monitor
-- Phase V, window function 2: LAG.
-- Business question: which borrowers pay later, or less, than their previous payment?
-- Decision: the loan officer phones these borrowers before the next instalment, not after it is missed.
-- Needs the demo data. RUN AS: mugisha_admin (F5).

SELECT loan_id, paid_date, amount_paid, previous_paid_date, days_since_previous,
       previous_amount, amount_paid - previous_amount AS change_in_amount
  FROM (SELECT rs.loan_id, r.paid_date, r.amount_paid,
               LAG(r.paid_date)   OVER (PARTITION BY rs.loan_id ORDER BY r.paid_date, r.repayment_id) AS previous_paid_date,
               LAG(r.amount_paid) OVER (PARTITION BY rs.loan_id ORDER BY r.paid_date, r.repayment_id) AS previous_amount,
               r.paid_date - LAG(r.paid_date) OVER (PARTITION BY rs.loan_id ORDER BY r.paid_date, r.repayment_id) AS days_since_previous
          FROM repayment r JOIN repayment_schedule rs ON rs.schedule_id = r.schedule_id)
 WHERE days_since_previous > 40 OR amount_paid < previous_amount
 ORDER BY days_since_previous DESC NULLS LAST, loan_id
 FETCH FIRST 20 ROWS ONLY;
