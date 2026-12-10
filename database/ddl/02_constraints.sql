-- Name: Mugisha Honore
-- Student ID: 20251SEN249
-- Group: B
-- Project: SACCO Micro-Loan Repayment and Arrears Early-Warning Monitor
-- Phase IV, Task 3 (part 2) and Task 4: primary, unique, check and foreign keys.
-- RUN AS: mugisha_admin, after 01_create_tables.sql (SQL Developer, F5).
-- Every constraint is named by the course convention and is ENABLED and VALIDATED.
-- Primary and unique key indexes are stored in the index tablespace sacco_idx.
-- Disbursed-before-posted is NOT a check: it is true for 6,679 of 6,735 Kiva loans.

-- ---------------------------------------------------------------- PRIMARY KEYS
ALTER TABLE sector             ADD CONSTRAINT pk_sector             PRIMARY KEY (sector_id)            USING INDEX TABLESPACE sacco_idx;
ALTER TABLE activity           ADD CONSTRAINT pk_activity           PRIMARY KEY (activity_id)          USING INDEX TABLESPACE sacco_idx;
ALTER TABLE branch             ADD CONSTRAINT pk_branch             PRIMARY KEY (branch_id)            USING INDEX TABLESPACE sacco_idx;
ALTER TABLE loan_product       ADD CONSTRAINT pk_loan_product       PRIMARY KEY (product_id)           USING INDEX TABLESPACE sacco_idx;
ALTER TABLE loan               ADD CONSTRAINT pk_loan               PRIMARY KEY (loan_id)              USING INDEX TABLESPACE sacco_idx;
ALTER TABLE member             ADD CONSTRAINT pk_member             PRIMARY KEY (member_id)            USING INDEX TABLESPACE sacco_idx;
ALTER TABLE loan_borrower      ADD CONSTRAINT pk_loan_borrower      PRIMARY KEY (loan_id, member_id)   USING INDEX TABLESPACE sacco_idx;
ALTER TABLE tag                ADD CONSTRAINT pk_tag                PRIMARY KEY (tag_id)               USING INDEX TABLESPACE sacco_idx;
ALTER TABLE loan_tag           ADD CONSTRAINT pk_loan_tag           PRIMARY KEY (loan_id, tag_id)      USING INDEX TABLESPACE sacco_idx;
ALTER TABLE guarantor          ADD CONSTRAINT pk_guarantor          PRIMARY KEY (guarantor_id)         USING INDEX TABLESPACE sacco_idx;
ALTER TABLE repayment_schedule ADD CONSTRAINT pk_repayment_schedule PRIMARY KEY (schedule_id)          USING INDEX TABLESPACE sacco_idx;
ALTER TABLE repayment          ADD CONSTRAINT pk_repayment          PRIMARY KEY (repayment_id)         USING INDEX TABLESPACE sacco_idx;
ALTER TABLE risk_assessment    ADD CONSTRAINT pk_risk_assessment    PRIMARY KEY (assessment_id)        USING INDEX TABLESPACE sacco_idx;
ALTER TABLE arrears_alert      ADD CONSTRAINT pk_arrears_alert      PRIMARY KEY (alert_id)             USING INDEX TABLESPACE sacco_idx;

-- ---------------------------------------------------------------- UNIQUE
ALTER TABLE sector             ADD CONSTRAINT uq_sector_sector_name                 UNIQUE (sector_name)               USING INDEX TABLESPACE sacco_idx;
ALTER TABLE activity           ADD CONSTRAINT uq_activity_activity_name             UNIQUE (activity_name)             USING INDEX TABLESPACE sacco_idx;
ALTER TABLE branch             ADD CONSTRAINT uq_branch_branch_code                 UNIQUE (branch_code)               USING INDEX TABLESPACE sacco_idx;
ALTER TABLE loan_product       ADD CONSTRAINT uq_loan_product_product_name          UNIQUE (product_name)              USING INDEX TABLESPACE sacco_idx;
ALTER TABLE loan_product       ADD CONSTRAINT uq_loan_product_repayment_interval    UNIQUE (repayment_interval)        USING INDEX TABLESPACE sacco_idx;
ALTER TABLE member             ADD CONSTRAINT uq_member_member_code                 UNIQUE (member_code)               USING INDEX TABLESPACE sacco_idx;
ALTER TABLE tag                ADD CONSTRAINT uq_tag_tag_name                       UNIQUE (tag_name)                  USING INDEX TABLESPACE sacco_idx;
ALTER TABLE guarantor          ADD CONSTRAINT uq_guarantor_loan_member              UNIQUE (loan_id, member_id)        USING INDEX TABLESPACE sacco_idx;
ALTER TABLE repayment_schedule ADD CONSTRAINT uq_repayment_schedule_loan_install    UNIQUE (loan_id, installment_no)   USING INDEX TABLESPACE sacco_idx;

-- ---------------------------------------------------------------- CHECK
ALTER TABLE loan_product       ADD CONSTRAINT ck_loan_product_repayment_interval    CHECK (repayment_interval IN ('monthly','bullet','irregular'));
ALTER TABLE loan_product       ADD CONSTRAINT ck_loan_product_interest_rate         CHECK (interest_rate BETWEEN 0 AND 100);
ALTER TABLE loan_product       ADD CONSTRAINT ck_loan_product_max_amount            CHECK (max_amount > 0);
ALTER TABLE loan_product       ADD CONSTRAINT ck_loan_product_max_term_months       CHECK (max_term_months > 0);
ALTER TABLE loan               ADD CONSTRAINT ck_loan_loan_amount                   CHECK (loan_amount > 0);
ALTER TABLE loan               ADD CONSTRAINT ck_loan_funded_amount                 CHECK (funded_amount >= 0 AND funded_amount <= loan_amount);
ALTER TABLE loan               ADD CONSTRAINT ck_loan_currency_code                 CHECK (currency_code IN ('RWF','USD'));
ALTER TABLE loan               ADD CONSTRAINT ck_loan_term_months                   CHECK (term_months > 0);
ALTER TABLE loan               ADD CONSTRAINT ck_loan_lender_count                  CHECK (lender_count >= 0);
ALTER TABLE loan               ADD CONSTRAINT ck_loan_status                        CHECK (status IN ('ACTIVE','CLOSED','IN_ARREARS','DEFAULTED'));
ALTER TABLE member             ADD CONSTRAINT ck_member_gender                      CHECK (gender IN ('female','male','unknown'));
ALTER TABLE guarantor          ADD CONSTRAINT ck_guarantor_amount_guaranteed        CHECK (amount_guaranteed > 0);
ALTER TABLE repayment_schedule ADD CONSTRAINT ck_repayment_schedule_installment_no  CHECK (installment_no > 0);
ALTER TABLE repayment_schedule ADD CONSTRAINT ck_repayment_schedule_amount_due      CHECK (amount_due > 0);
ALTER TABLE repayment_schedule ADD CONSTRAINT ck_repayment_schedule_status          CHECK (status IN ('PENDING','PAID','PARTIAL','OVERDUE'));
ALTER TABLE repayment          ADD CONSTRAINT ck_repayment_amount_paid              CHECK (amount_paid > 0);
ALTER TABLE risk_assessment    ADD CONSTRAINT ck_risk_assessment_risk_score         CHECK (risk_score BETWEEN 0 AND 100);
ALTER TABLE risk_assessment    ADD CONSTRAINT ck_risk_assessment_risk_band          CHECK (risk_band IN ('LOW','MEDIUM','HIGH'));
ALTER TABLE arrears_alert      ADD CONSTRAINT ck_arrears_alert_days_overdue         CHECK (days_overdue > 0);
ALTER TABLE arrears_alert      ADD CONSTRAINT ck_arrears_alert_par_bucket           CHECK (par_bucket IN (30,60,90));
ALTER TABLE arrears_alert      ADD CONSTRAINT ck_arrears_alert_resolved             CHECK (resolved IN ('Y','N'));

-- ---------------------------------------------------------------- FOREIGN KEYS (Task 4 rules)
-- NO ACTION (Oracle default): parent cannot be deleted while children exist.
ALTER TABLE activity           ADD CONSTRAINT fk_activity_sector              FOREIGN KEY (sector_id)   REFERENCES sector (sector_id);
ALTER TABLE loan               ADD CONSTRAINT fk_loan_branch                  FOREIGN KEY (branch_id)   REFERENCES branch (branch_id);
ALTER TABLE loan               ADD CONSTRAINT fk_loan_loan_product            FOREIGN KEY (product_id)  REFERENCES loan_product (product_id);
ALTER TABLE loan_borrower      ADD CONSTRAINT fk_loan_borrower_member         FOREIGN KEY (member_id)   REFERENCES member (member_id);
ALTER TABLE guarantor          ADD CONSTRAINT fk_guarantor_member             FOREIGN KEY (member_id)   REFERENCES member (member_id);
ALTER TABLE repayment_schedule ADD CONSTRAINT fk_repayment_schedule_loan      FOREIGN KEY (loan_id)     REFERENCES loan (loan_id);
ALTER TABLE repayment          ADD CONSTRAINT fk_repayment_repayment_schedule FOREIGN KEY (schedule_id) REFERENCES repayment_schedule (schedule_id);
-- ON DELETE SET NULL: the loan stays on record if its activity category is retired.
ALTER TABLE loan               ADD CONSTRAINT fk_loan_activity                FOREIGN KEY (activity_id) REFERENCES activity (activity_id) ON DELETE SET NULL;
-- ON DELETE CASCADE: link rows and derived rows cannot exist without their parent.
ALTER TABLE loan_borrower      ADD CONSTRAINT fk_loan_borrower_loan           FOREIGN KEY (loan_id)     REFERENCES loan (loan_id) ON DELETE CASCADE;
ALTER TABLE loan_tag           ADD CONSTRAINT fk_loan_tag_loan                FOREIGN KEY (loan_id)     REFERENCES loan (loan_id) ON DELETE CASCADE;
ALTER TABLE loan_tag           ADD CONSTRAINT fk_loan_tag_tag                 FOREIGN KEY (tag_id)      REFERENCES tag (tag_id) ON DELETE CASCADE;
ALTER TABLE guarantor          ADD CONSTRAINT fk_guarantor_loan               FOREIGN KEY (loan_id)     REFERENCES loan (loan_id) ON DELETE CASCADE;
ALTER TABLE risk_assessment    ADD CONSTRAINT fk_risk_assessment_member       FOREIGN KEY (member_id)   REFERENCES member (member_id) ON DELETE CASCADE;
ALTER TABLE arrears_alert      ADD CONSTRAINT fk_arrears_alert_loan           FOREIGN KEY (loan_id)     REFERENCES loan (loan_id) ON DELETE CASCADE;

-- ---------------------------------------------------------------- CHECK THE RESULT (screenshot)
-- Status of every constraint: all must be ENABLED and VALIDATED.
SELECT table_name, constraint_name, constraint_type AS type, delete_rule, status, validated
  FROM user_constraints
 WHERE table_name <> 'STG_KIVA_LOANS'
 ORDER BY table_name, constraint_type, constraint_name;

-- Constraints with a system-generated name: must be 0.
SELECT COUNT(*) AS system_named
  FROM user_constraints
 WHERE table_name <> 'STG_KIVA_LOANS' AND generated = 'GENERATED NAME';

-- Constraints that are not enabled and validated: must be 0.
SELECT COUNT(*) AS not_enabled_or_validated
  FROM user_constraints
 WHERE table_name <> 'STG_KIVA_LOANS' AND constraint_type IN ('P','U','R','C')
   AND (status <> 'ENABLED' OR validated <> 'VALIDATED');