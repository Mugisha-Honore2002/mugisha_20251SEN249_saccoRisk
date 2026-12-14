// Allowlist prevents clients from injecting arbitrary table names into SQL.
export const TABLES = {
  sectors: "SECTOR",
  activities: "ACTIVITY",
  branches: "BRANCH",
  products: "LOAN_PRODUCT",
  loans: "LOAN",
  members: "MEMBER",
  borrowers: "LOAN_BORROWER",
  tags: "TAG",
  loanTags: "LOAN_TAG",
  guarantors: "GUARANTOR",
  schedules: "REPAYMENT_SCHEDULE",
  repayments: "REPAYMENT",
  riskAssessments: "RISK_ASSESSMENT",
  arrearsAlerts: "ARREARS_ALERT",
};
