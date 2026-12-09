-- Name: Mugisha Honore
-- Student ID: 20251SEN249
-- Group: B
-- Project: SACCO Micro-Loan Repayment and Arrears Early-Warning Monitor
-- Phase IV, Task 3 (part 1): sequences and tables, parent tables before child tables.
-- RUN AS: mugisha_admin on b_20251sen249_mugisha_sacco_db (SQL Developer, F5 = Run Script).
-- Tables go in sacco_data. Keys, unique, check and foreign-key constraints are added in
-- 02_constraints.sql. NOT NULL constraints are named here (nn_<table>_<column>).
-- Ids come from sequences (seq_<table>) used as column defaults.

-- TO REDO (uncomment and run once, then run this script again):
-- DROP TABLE arrears_alert, risk_assessment, repayment, repayment_schedule, guarantor,
--            loan_tag, tag, loan_borrower, member, loan, loan_product, branch, activity, sector
--            CASCADE CONSTRAINTS PURGE;
-- (then drop each sequence: DROP SEQUENCE seq_sector; and so on)

CREATE SEQUENCE seq_sector              START WITH 1 INCREMENT BY 1 NOCYCLE;
CREATE SEQUENCE seq_activity            START WITH 1 INCREMENT BY 1 NOCYCLE;
CREATE SEQUENCE seq_branch              START WITH 1 INCREMENT BY 1 NOCYCLE;
CREATE SEQUENCE seq_loan_product        START WITH 1 INCREMENT BY 1 NOCYCLE;
CREATE SEQUENCE seq_member              START WITH 1 INCREMENT BY 1 NOCYCLE;
CREATE SEQUENCE seq_tag                 START WITH 1 INCREMENT BY 1 NOCYCLE;
CREATE SEQUENCE seq_guarantor           START WITH 1 INCREMENT BY 1 NOCYCLE;
CREATE SEQUENCE seq_repayment_schedule  START WITH 1 INCREMENT BY 1 NOCYCLE;
CREATE SEQUENCE seq_repayment           START WITH 1 INCREMENT BY 1 NOCYCLE;
CREATE SEQUENCE seq_risk_assessment     START WITH 1 INCREMENT BY 1 NOCYCLE;
CREATE SEQUENCE seq_arrears_alert       START WITH 1 INCREMENT BY 1 NOCYCLE;

CREATE TABLE sector (
  sector_id    NUMBER(5)     DEFAULT seq_sector.NEXTVAL CONSTRAINT nn_sector_sector_id NOT NULL,
  sector_name  VARCHAR2(100) CONSTRAINT nn_sector_sector_name NOT NULL
) TABLESPACE sacco_data;

CREATE TABLE activity (
  activity_id    NUMBER(5)     DEFAULT seq_activity.NEXTVAL CONSTRAINT nn_activity_activity_id NOT NULL,
  activity_name  VARCHAR2(100) CONSTRAINT nn_activity_activity_name NOT NULL,
  sector_id      NUMBER(5)     CONSTRAINT nn_activity_sector_id NOT NULL
) TABLESPACE sacco_data;

CREATE TABLE branch (
  branch_id    NUMBER(5)     DEFAULT seq_branch.NEXTVAL CONSTRAINT nn_branch_branch_id NOT NULL,
  branch_code  NUMBER(10)    CONSTRAINT nn_branch_branch_code NOT NULL,
  branch_name  VARCHAR2(100) CONSTRAINT nn_branch_branch_name NOT NULL
) TABLESPACE sacco_data;

CREATE TABLE loan_product (
  product_id          NUMBER(3)     DEFAULT seq_loan_product.NEXTVAL CONSTRAINT nn_loan_product_product_id NOT NULL,
  product_name        VARCHAR2(60)  CONSTRAINT nn_loan_product_product_name NOT NULL,
  repayment_interval  VARCHAR2(20)  CONSTRAINT nn_loan_product_repayment_interval NOT NULL,
  interest_rate       NUMBER(5,2)   CONSTRAINT nn_loan_product_interest_rate NOT NULL,
  max_amount          NUMBER(12,2)  CONSTRAINT nn_loan_product_max_amount NOT NULL,
  max_term_months     NUMBER(3)     CONSTRAINT nn_loan_product_max_term_months NOT NULL
) TABLESPACE sacco_data;

CREATE TABLE loan (
  loan_id        NUMBER(10)     CONSTRAINT nn_loan_loan_id NOT NULL,
  branch_id      NUMBER(5)      CONSTRAINT nn_loan_branch_id NOT NULL,
  product_id     NUMBER(3)      CONSTRAINT nn_loan_product_id NOT NULL,
  activity_id    NUMBER(5),
  loan_amount    NUMBER(12,2)   CONSTRAINT nn_loan_loan_amount NOT NULL,
  funded_amount  NUMBER(12,2)   CONSTRAINT nn_loan_funded_amount NOT NULL,
  currency_code  VARCHAR2(3)    CONSTRAINT nn_loan_currency_code NOT NULL,
  purpose_text   VARCHAR2(4000),
  term_months    NUMBER(3)      CONSTRAINT nn_loan_term_months NOT NULL,
  lender_count   NUMBER(5)      DEFAULT 0 CONSTRAINT nn_loan_lender_count NOT NULL,
  region_name    VARCHAR2(200),
  posted_at      DATE           CONSTRAINT nn_loan_posted_at NOT NULL,
  disbursed_at   DATE,
  funded_at      DATE,
  status         VARCHAR2(15)   DEFAULT 'ACTIVE' CONSTRAINT nn_loan_status NOT NULL
) TABLESPACE sacco_data;

CREATE TABLE member (
  member_id    NUMBER(10)    DEFAULT seq_member.NEXTVAL CONSTRAINT nn_member_member_id NOT NULL,
  member_code  VARCHAR2(20)  CONSTRAINT nn_member_member_code NOT NULL,
  gender       VARCHAR2(10)  DEFAULT 'unknown' CONSTRAINT nn_member_gender NOT NULL,
  join_date    DATE          CONSTRAINT nn_member_join_date NOT NULL
) TABLESPACE sacco_data;

CREATE TABLE loan_borrower (
  loan_id    NUMBER(10)  CONSTRAINT nn_loan_borrower_loan_id NOT NULL,
  member_id  NUMBER(10)  CONSTRAINT nn_loan_borrower_member_id NOT NULL
) TABLESPACE sacco_data;

CREATE TABLE tag (
  tag_id    NUMBER(5)     DEFAULT seq_tag.NEXTVAL CONSTRAINT nn_tag_tag_id NOT NULL,
  tag_name  VARCHAR2(100) CONSTRAINT nn_tag_tag_name NOT NULL
) TABLESPACE sacco_data;

CREATE TABLE loan_tag (
  loan_id  NUMBER(10)  CONSTRAINT nn_loan_tag_loan_id NOT NULL,
  tag_id   NUMBER(5)   CONSTRAINT nn_loan_tag_tag_id NOT NULL
) TABLESPACE sacco_data;

CREATE TABLE guarantor (
  guarantor_id       NUMBER(10)    DEFAULT seq_guarantor.NEXTVAL CONSTRAINT nn_guarantor_guarantor_id NOT NULL,
  loan_id            NUMBER(10)    CONSTRAINT nn_guarantor_loan_id NOT NULL,
  member_id          NUMBER(10)    CONSTRAINT nn_guarantor_member_id NOT NULL,
  amount_guaranteed  NUMBER(12,2)  CONSTRAINT nn_guarantor_amount_guaranteed NOT NULL
) TABLESPACE sacco_data;

CREATE TABLE repayment_schedule (
  schedule_id     NUMBER(10)    DEFAULT seq_repayment_schedule.NEXTVAL CONSTRAINT nn_repayment_schedule_schedule_id NOT NULL,
  loan_id         NUMBER(10)    CONSTRAINT nn_repayment_schedule_loan_id NOT NULL,
  installment_no  NUMBER(3)     CONSTRAINT nn_repayment_schedule_installment_no NOT NULL,
  due_date        DATE          CONSTRAINT nn_repayment_schedule_due_date NOT NULL,
  amount_due      NUMBER(12,2)  CONSTRAINT nn_repayment_schedule_amount_due NOT NULL,
  status          VARCHAR2(10)  DEFAULT 'PENDING' CONSTRAINT nn_repayment_schedule_status NOT NULL
) TABLESPACE sacco_data;

CREATE TABLE repayment (
  repayment_id  NUMBER(10)    DEFAULT seq_repayment.NEXTVAL CONSTRAINT nn_repayment_repayment_id NOT NULL,
  schedule_id   NUMBER(10)    CONSTRAINT nn_repayment_schedule_id NOT NULL,
  paid_date     DATE          CONSTRAINT nn_repayment_paid_date NOT NULL,
  amount_paid   NUMBER(12,2)  CONSTRAINT nn_repayment_amount_paid NOT NULL
) TABLESPACE sacco_data;

CREATE TABLE risk_assessment (
  assessment_id  NUMBER(10)   DEFAULT seq_risk_assessment.NEXTVAL CONSTRAINT nn_risk_assessment_assessment_id NOT NULL,
  member_id      NUMBER(10)   CONSTRAINT nn_risk_assessment_member_id NOT NULL,
  risk_score     NUMBER(5,2)  CONSTRAINT nn_risk_assessment_risk_score NOT NULL,
  risk_band      VARCHAR2(10) CONSTRAINT nn_risk_assessment_risk_band NOT NULL,
  assessed_at    DATE         DEFAULT SYSDATE CONSTRAINT nn_risk_assessment_assessed_at NOT NULL
) TABLESPACE sacco_data;

CREATE TABLE arrears_alert (
  alert_id      NUMBER(10)  DEFAULT seq_arrears_alert.NEXTVAL CONSTRAINT nn_arrears_alert_alert_id NOT NULL,
  loan_id       NUMBER(10)  CONSTRAINT nn_arrears_alert_loan_id NOT NULL,
  days_overdue  NUMBER(4)   CONSTRAINT nn_arrears_alert_days_overdue NOT NULL,
  par_bucket    NUMBER(3)   CONSTRAINT nn_arrears_alert_par_bucket NOT NULL,
  raised_at     DATE        DEFAULT SYSDATE CONSTRAINT nn_arrears_alert_raised_at NOT NULL,
  resolved      CHAR(1)     DEFAULT 'N' CONSTRAINT nn_arrears_alert_resolved NOT NULL
) TABLESPACE sacco_data;

-- Check: 14 tables created
SELECT table_name FROM user_tables
 WHERE table_name <> 'STG_KIVA_LOANS' ORDER BY table_name;
