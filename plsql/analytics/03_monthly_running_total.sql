-- Name: Mugisha Honore
-- Student ID: 20251SEN249
-- Group: B
-- Project: SACCO Micro-Loan Repayment and Arrears Early-Warning Monitor
-- Phase V, window function 3: running total with SUM() OVER.
-- Business question: how much has been lent in total up to each month, per currency?
-- Decision: management checks whether lending grows faster than the funds available, and plans liquidity.
-- Uses all 6,735 loans. RUN AS: mugisha_admin (F5).

SELECT TRUNC(posted_at, 'MM') AS month_start, currency_code,
       COUNT(*) AS loans_in_month,
       SUM(loan_amount) AS lent_in_month,
       SUM(SUM(loan_amount)) OVER (PARTITION BY currency_code ORDER BY TRUNC(posted_at, 'MM')
                                   ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS running_total
  FROM loan
 GROUP BY TRUNC(posted_at, 'MM'), currency_code
 ORDER BY currency_code, month_start
 FETCH FIRST 24 ROWS ONLY;
