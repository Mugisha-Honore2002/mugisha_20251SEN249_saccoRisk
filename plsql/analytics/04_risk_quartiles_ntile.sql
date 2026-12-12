-- Name: Mugisha Honore
-- Student ID: 20251SEN249
-- Group: B
-- Project: SACCO Micro-Loan Repayment and Arrears Early-Warning Monitor
-- Phase V, window function 4: NTILE and ROW_NUMBER.
-- Business question: using each member's latest risk score, which quarter of the members is the riskiest?
-- Decision: members in quartile 1 get closer follow-up and smaller new limits.
-- Needs the demo data. RUN AS: mugisha_admin (F5).

SELECT m.member_code, x.risk_score, x.risk_band,
       NTILE(4) OVER (ORDER BY x.risk_score DESC) AS risk_quartile
  FROM (SELECT member_id, risk_score, risk_band,
               ROW_NUMBER() OVER (PARTITION BY member_id ORDER BY assessed_at DESC, assessment_id DESC) AS rn
          FROM risk_assessment) x
  JOIN member m ON m.member_id = x.member_id
 WHERE x.rn = 1
 ORDER BY x.risk_score DESC, m.member_code
 FETCH FIRST 20 ROWS ONLY;
