-- Name: Mugisha Honore
-- Student ID: 20251SEN249
-- Group: B
-- Project: SACCO Micro-Loan Repayment and Arrears Early-Warning Monitor
-- Phase IV, Task 10: subqueries.

-- Q1. Correlated subquery: loans above the average amount of their own product and currency.
-- Question: which loans are unusually large for their kind?
SELECT l.loan_id, l.product_id, l.currency_code, l.loan_amount
  FROM loan l
 WHERE l.loan_amount > (SELECT AVG(x.loan_amount) FROM loan x
                         WHERE x.product_id = l.product_id AND x.currency_code = l.currency_code)
 ORDER BY l.loan_amount DESC FETCH FIRST 10 ROWS ONLY;

-- Q2. Subquery in HAVING: branches with more loans than the average branch.
SELECT b.branch_name, COUNT(*) AS loans
  FROM loan l JOIN branch b ON b.branch_id = l.branch_id
 GROUP BY b.branch_name
HAVING COUNT(*) > (SELECT AVG(cnt) FROM (SELECT COUNT(*) AS cnt FROM loan GROUP BY branch_id));

-- Q3. NOT EXISTS: activities that have no loan.  Question: which categories are never used?
SELECT a.activity_name
  FROM activity a
 WHERE NOT EXISTS (SELECT 1 FROM loan l WHERE l.activity_id = a.activity_id);

-- Q4. IN with a subquery: loans that carry the tag '#Repeat Borrower'.
SELECT COUNT(*) AS repeat_borrower_loans
  FROM loan
 WHERE loan_id IN (SELECT lt.loan_id FROM loan_tag lt JOIN tag t ON t.tag_id = lt.tag_id
                    WHERE t.tag_name = '#Repeat Borrower');
