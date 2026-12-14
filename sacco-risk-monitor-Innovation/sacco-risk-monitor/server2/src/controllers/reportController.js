import oracledb from 'oracledb';
import { withConnection } from '../config/db.js';

// Fixed queries copied from plsql/analytics. No user input reaches the SQL.
const REPORTS = [
  {
    "title": "Branch arrears rank",
    "question": "Which branches hold the most overdue money?",
    "sql": "SELECT branch_name, currency_code, loans_in_arrears, overdue_amount,\n       RANK() OVER (PARTITION BY currency_code ORDER BY overdue_amount DESC) AS arrears_rank,\n       ROUND(100 * RATIO_TO_REPORT(overdue_amount) OVER (PARTITION BY currency_code), 1) AS pct_of_arrears\n  FROM (SELECT b.branch_name, l.currency_code,\n               COUNT(DISTINCT rs.loan_id) AS loans_in_arrears,\n               SUM(rs.amount_due - NVL(p.paid, 0)) AS overdue_amount\n          FROM repayment_schedule rs\n          JOIN loan l   ON l.loan_id = rs.loan_id\n          JOIN branch b ON b.branch_id = l.branch_id\n          LEFT JOIN (SELECT schedule_id, SUM(amount_paid) AS paid FROM repayment GROUP BY schedule_id) p\n                 ON p.schedule_id = rs.schedule_id\n         WHERE rs.status = 'OVERDUE'\n         GROUP BY b.branch_name, l.currency_code)\n ORDER BY currency_code, arrears_rank"
  },
  {
    "title": "Payment gaps",
    "question": "Which loans show long gaps or smaller payments?",
    "sql": "SELECT loan_id, paid_date, amount_paid, previous_paid_date, days_since_previous,\n       previous_amount, amount_paid - previous_amount AS change_in_amount\n  FROM (SELECT rs.loan_id, r.paid_date, r.amount_paid,\n               LAG(r.paid_date)   OVER (PARTITION BY rs.loan_id ORDER BY r.paid_date, r.repayment_id) AS previous_paid_date,\n               LAG(r.amount_paid) OVER (PARTITION BY rs.loan_id ORDER BY r.paid_date, r.repayment_id) AS previous_amount,\n               r.paid_date - LAG(r.paid_date) OVER (PARTITION BY rs.loan_id ORDER BY r.paid_date, r.repayment_id) AS days_since_previous\n          FROM repayment r JOIN repayment_schedule rs ON rs.schedule_id = r.schedule_id)\n WHERE days_since_previous > 40 OR amount_paid < previous_amount\n ORDER BY days_since_previous DESC NULLS LAST, loan_id\n FETCH FIRST 20 ROWS ONLY"
  },
  {
    "title": "Monthly lending",
    "question": "How much was lent each month, with a running total?",
    "sql": "SELECT TRUNC(posted_at, 'MM') AS month_start, currency_code,\n       COUNT(*) AS loans_in_month,\n       SUM(loan_amount) AS lent_in_month,\n       SUM(SUM(loan_amount)) OVER (PARTITION BY currency_code ORDER BY TRUNC(posted_at, 'MM')\n                                   ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS running_total\n  FROM loan\n GROUP BY TRUNC(posted_at, 'MM'), currency_code\n ORDER BY currency_code, month_start\n FETCH FIRST 24 ROWS ONLY"
  },
  {
    "title": "Risk quartiles",
    "question": "Which members have the highest risk scores?",
    "sql": "SELECT m.member_code, x.risk_score, x.risk_band,\n       NTILE(4) OVER (ORDER BY x.risk_score DESC) AS risk_quartile\n  FROM (SELECT member_id, risk_score, risk_band,\n               ROW_NUMBER() OVER (PARTITION BY member_id ORDER BY assessed_at DESC, assessment_id DESC) AS rn\n          FROM risk_assessment) x\n  JOIN member m ON m.member_id = x.member_id\n WHERE x.rn = 1\n ORDER BY x.risk_score DESC, m.member_code\n FETCH FIRST 20 ROWS ONLY"
  },
  {
    "title": "Sector share",
    "question": "How is lending split across sectors?",
    "sql": "SELECT currency_code, sector_name, loans, total_amount,\n       ROUND(100 * RATIO_TO_REPORT(total_amount) OVER (PARTITION BY currency_code), 1) AS pct_of_currency,\n       DENSE_RANK() OVER (PARTITION BY currency_code ORDER BY total_amount DESC) AS sector_rank\n  FROM (SELECT l.currency_code, s.sector_name, COUNT(*) AS loans, SUM(l.loan_amount) AS total_amount\n          FROM loan l\n          JOIN activity a ON a.activity_id = l.activity_id\n          JOIN sector s   ON s.sector_id = a.sector_id\n         GROUP BY l.currency_code, s.sector_name)\n ORDER BY currency_code, sector_rank\n FETCH FIRST 20 ROWS ONLY"
  }
];

export async function getReport(req,res,next){
  try{
    const report=REPORTS[Number(req.params.id)-1];
    if(!report) return res.status(404).json({success:false,message:'Unknown report.'});
    const r=await withConnection(c=>c.execute(report.sql,{},{outFormat:oracledb.OUT_FORMAT_OBJECT}));
    res.json({success:true,title:report.title,question:report.question,columns:r.metaData.map(m=>m.name),rows:r.rows});
  }catch(e){next(e)}
}
