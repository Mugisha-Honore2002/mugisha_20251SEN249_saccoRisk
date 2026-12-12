-- Name: Mugisha Honore
-- Student ID: 20251SEN249
-- Group: B
-- Project: SACCO Micro-Loan Repayment and Arrears Early-Warning Monitor
-- Phase V, window function 1: RANK and RATIO_TO_REPORT.
-- Business question: which branches hold the largest overdue balance, and what share of all arrears is that?
-- Decision: the head office sends the collections team first to the branch ranked 1, and reviews its lending.
-- Needs the demo data (plsql/06_build_demo_data.sql). RUN AS: mugisha_admin (F5).

SELECT branch_name, currency_code, loans_in_arrears, overdue_amount,
       RANK() OVER (PARTITION BY currency_code ORDER BY overdue_amount DESC) AS arrears_rank,
       ROUND(100 * RATIO_TO_REPORT(overdue_amount) OVER (PARTITION BY currency_code), 1) AS pct_of_arrears
  FROM (SELECT b.branch_name, l.currency_code,
               COUNT(DISTINCT rs.loan_id) AS loans_in_arrears,
               SUM(rs.amount_due - NVL(p.paid, 0)) AS overdue_amount
          FROM repayment_schedule rs
          JOIN loan l   ON l.loan_id = rs.loan_id
          JOIN branch b ON b.branch_id = l.branch_id
          LEFT JOIN (SELECT schedule_id, SUM(amount_paid) AS paid FROM repayment GROUP BY schedule_id) p
                 ON p.schedule_id = rs.schedule_id
         WHERE rs.status = 'OVERDUE'
         GROUP BY b.branch_name, l.currency_code)
 ORDER BY currency_code, arrears_rank;
