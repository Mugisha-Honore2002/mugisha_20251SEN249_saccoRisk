-- Name: Mugisha Honore
-- Student ID: 20251SEN249
-- Group: B
-- Project: SACCO Micro-Loan Repayment and Arrears Early-Warning Monitor
-- Phase V: settings table. Values that may change live here, not in the code.
-- RUN AS: mugisha_admin on b_20251sen249_mugisha_sacco_db (SQL Developer, F5). Run ONCE, first.

CREATE TABLE app_config (
  config_key    VARCHAR2(40)   CONSTRAINT nn_app_config_config_key NOT NULL,
  config_value  VARCHAR2(100)  CONSTRAINT nn_app_config_config_value NOT NULL,
  description   VARCHAR2(200)
) TABLESPACE sacco_data;

ALTER TABLE app_config ADD CONSTRAINT pk_app_config PRIMARY KEY (config_key) USING INDEX TABLESPACE sacco_idx;

INSERT INTO app_config VALUES ('REPORTING_DATE', '2014-07-31', 'Date used as "today" for arrears (YYYY-MM-DD). Kiva loans are from 2014, so SYSDATE would make every instalment overdue.');
INSERT INTO app_config VALUES ('PAR_LOW',        '30',  'Days past due where portfolio-at-risk starts (PAR30)');
INSERT INTO app_config VALUES ('PAR_MID',        '60',  'Days past due for the PAR60 group');
INSERT INTO app_config VALUES ('PAR_HIGH',       '90',  'Days past due for the PAR90 group');
INSERT INTO app_config VALUES ('DEFAULT_DAYS',   '180', 'Days past due after which a loan is marked DEFAULTED');
INSERT INTO app_config VALUES ('RISK_MEDIUM',    '30',  'Risk score where the MEDIUM band starts');
INSERT INTO app_config VALUES ('RISK_HIGH',      '60',  'Risk score where the HIGH band starts');
INSERT INTO app_config VALUES ('W_LATE',         '50',  'Risk score weight: share of late or unpaid instalments');
INSERT INTO app_config VALUES ('W_DPD',          '30',  'Risk score weight: worst delay in days');
INSERT INTO app_config VALUES ('W_SIZE',         '10',  'Risk score weight: loan size against the product limit');
INSERT INTO app_config VALUES ('W_COVER',        '10',  'Risk score weight: missing guarantor cover');
INSERT INTO app_config VALUES ('DEMO_LOAN_COUNT','500', 'Number of earliest-posted loans that get a generated schedule and payment history');
COMMIT;

SELECT config_key, config_value FROM app_config ORDER BY config_key;
