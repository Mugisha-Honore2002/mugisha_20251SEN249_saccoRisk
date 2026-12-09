-- Name: Mugisha Honore
-- Student ID: 20251SEN249
-- Group: B
-- Project: SACCO Micro-Loan Repayment and Arrears Early-Warning Monitor
-- Phase IV, Task 10: GROUP BY queries. Amounts are grouped by currency so RWF and USD are never added.

-- Q1. Loans and amounts per sector.  Question: which sectors hold the most lending?
SELECT s.sector_name, l.currency_code, COUNT(*) AS loans, SUM(l.loan_amount) AS total_amount
  FROM loan l JOIN activity a ON a.activity_id = l.activity_id JOIN sector s ON s.sector_id = a.sector_id
 GROUP BY s.sector_name, l.currency_code
 ORDER BY loans DESC;

-- Q2. Loans per repayment interval with average term.  Question: how is lending split by product?
SELECT p.repayment_interval, COUNT(*) AS loans, ROUND(AVG(l.term_months), 1) AS avg_term_months
  FROM loan l JOIN loan_product p ON p.product_id = l.product_id
 GROUP BY p.repayment_interval ORDER BY loans DESC;

-- Q3. Loans posted per year.  Question: how has lending grown?
SELECT TO_CHAR(posted_at, 'YYYY') AS year_posted, COUNT(*) AS loans
  FROM loan GROUP BY TO_CHAR(posted_at, 'YYYY') ORDER BY year_posted;

-- Q4. Only groups above a size (HAVING).  Question: which branches have more than 100 loans?
SELECT b.branch_name, COUNT(*) AS loans
  FROM loan l JOIN branch b ON b.branch_id = l.branch_id
 GROUP BY b.branch_name HAVING COUNT(*) > 100 ORDER BY loans DESC;
