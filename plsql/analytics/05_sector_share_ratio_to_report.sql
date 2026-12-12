-- Name: Mugisha Honore
-- Student ID: 20251SEN249
-- Group: B
-- Project: SACCO Micro-Loan Repayment and Arrears Early-Warning Monitor
-- Phase V, window function 5: RATIO_TO_REPORT and DENSE_RANK.
-- Business question: which sectors hold the biggest share of the lending, per currency?
-- Decision: if one sector holds too large a share, the committee sets a limit to spread the risk.
-- Uses all 6,735 loans. RUN AS: mugisha_admin (F5).

SELECT currency_code, sector_name, loans, total_amount,
       ROUND(100 * RATIO_TO_REPORT(total_amount) OVER (PARTITION BY currency_code), 1) AS pct_of_currency,
       DENSE_RANK() OVER (PARTITION BY currency_code ORDER BY total_amount DESC) AS sector_rank
  FROM (SELECT l.currency_code, s.sector_name, COUNT(*) AS loans, SUM(l.loan_amount) AS total_amount
          FROM loan l
          JOIN activity a ON a.activity_id = l.activity_id
          JOIN sector s   ON s.sector_id = a.sector_id
         GROUP BY l.currency_code, s.sector_name)
 ORDER BY currency_code, sector_rank
 FETCH FIRST 20 ROWS ONLY;
