-- Name: Mugisha Honore
-- Student ID: 20251SEN249
-- Group: B
-- Project: SACCO Micro-Loan Repayment and Arrears Early-Warning Monitor
-- Phase IV, Task 10: join queries.

-- Q1. Loans with branch, product, sector and activity (four joins, outer where the activity may be empty).
-- Business question: which loans sit in which part of the portfolio?
SELECT l.loan_id, b.branch_name, p.product_name, s.sector_name, a.activity_name, l.loan_amount, l.currency_code
  FROM loan l
  JOIN branch b        ON b.branch_id = l.branch_id
  JOIN loan_product p  ON p.product_id = l.product_id
  LEFT JOIN activity a ON a.activity_id = l.activity_id
  LEFT JOIN sector s   ON s.sector_id = a.sector_id
 ORDER BY l.loan_amount DESC FETCH FIRST 10 ROWS ONLY;

-- Q2. Group loans: borrowers per loan, through the junction table.
-- Business question: which loans have the most borrowers (the highest joint-liability exposure)?
SELECT l.loan_id, COUNT(lb.member_id) AS borrowers, l.loan_amount
  FROM loan l JOIN loan_borrower lb ON lb.loan_id = l.loan_id
 GROUP BY l.loan_id, l.loan_amount
 ORDER BY borrowers DESC FETCH FIRST 10 ROWS ONLY;

-- Q3. Tags of one loan, through the junction table.
SELECT l.loan_id, t.tag_name
  FROM loan l JOIN loan_tag lt ON lt.loan_id = l.loan_id JOIN tag t ON t.tag_id = lt.tag_id
 WHERE l.loan_id = 657116;
