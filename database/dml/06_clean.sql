-- Name: Mugisha Honore
-- Student ID: 20251SEN249
-- Group: B
-- Project: SACCO Micro-Loan Repayment and Arrears Early-Warning Monitor
-- Phase IV, Task 8: clean the staging table and record how many rows each step changed.
-- RUN AS: mugisha_admin on b_20251sen249_mugisha_sacco_db (SQL Developer, F5). Run once.
-- Steps: 1 trim spaces, 2 standardise case, 3 look for spelling variants, 4 remove duplicates,
--        5 prove every number and date can be converted. The result is in stg_clean_log.

ALTER SESSION SET NLS_NUMERIC_CHARACTERS = '.,';

CREATE TABLE stg_clean_log (
  step_no       NUMBER(3),
  step_name     VARCHAR2(200),
  rows_changed  NUMBER,
  logged_at     DATE DEFAULT SYSDATE
) TABLESPACE sacco_data;

-- Step 0 happened before the load, outside Oracle: scripts/make_rw_csv.py.
INSERT INTO stg_clean_log (step_no, step_name, rows_changed)
VALUES (0, 'Before load (make_rw_csv.py): line break or tab in use_text replaced by a space', 2);

DECLARE
  v_rows  NUMBER;
  PROCEDURE log_step (p_no NUMBER, p_name VARCHAR2, p_rows NUMBER) IS
  BEGIN
    INSERT INTO stg_clean_log (step_no, step_name, rows_changed) VALUES (p_no, p_name, p_rows);
  END log_step;
BEGIN
  -- Step 1: trim leading and trailing spaces, one column at a time.
  -- Column names come from the data dictionary, not from user input.
  FOR c IN (SELECT column_name FROM user_tab_columns
             WHERE table_name = 'STG_KIVA_LOANS' ORDER BY column_id) LOOP
    EXECUTE IMMEDIATE 'UPDATE stg_kiva_loans SET ' || c.column_name || ' = TRIM(' || c.column_name
                      || ') WHERE ' || c.column_name || ' <> TRIM(' || c.column_name || ')';
    log_step(1, 'Trim spaces: ' || c.column_name, SQL%ROWCOUNT);
  END LOOP;

  -- Step 2: standardise case of coded values.
  UPDATE stg_kiva_loans SET repayment_interval = LOWER(repayment_interval)
   WHERE repayment_interval <> LOWER(repayment_interval);
  log_step(2, 'Lower case: repayment_interval', SQL%ROWCOUNT);
  UPDATE stg_kiva_loans SET currency = UPPER(currency) WHERE currency <> UPPER(currency);
  log_step(2, 'Upper case: currency', SQL%ROWCOUNT);

  -- Step 3: spelling variants that differ only by case. The Phase II profile found none
  -- in Rwanda; this proves it. If a variant is found, merge it by hand before loading.
  FOR c IN (SELECT column_value AS col
              FROM TABLE(sys.odcivarchar2list('activity','sector','region','repayment_interval','currency'))) LOOP
    EXECUTE IMMEDIATE 'SELECT COUNT(DISTINCT ' || c.col || ') - COUNT(DISTINCT LOWER(' || c.col
                      || ')) FROM stg_kiva_loans' INTO v_rows;
    log_step(3, 'Spelling variants found (case only): ' || c.col, v_rows);
    IF v_rows > 0 THEN
      RAISE_APPLICATION_ERROR(-20010, 'Spelling variants found in ' || c.col || ': merge them first');
    END IF;
  END LOOP;

  -- Step 4: remove duplicate loans (same id), keeping one row.
  DELETE FROM stg_kiva_loans
   WHERE ROWID NOT IN (SELECT MIN(ROWID) FROM stg_kiva_loans GROUP BY id);
  log_step(4, 'Duplicate loan ids removed', SQL%ROWCOUNT);

  -- Step 5: every number and date must convert, or the load would fail.
  FOR c IN (SELECT column_value AS col
              FROM TABLE(sys.odcivarchar2list('id','funded_amount','loan_amount','partner_id',
                                              'term_in_months','lender_count'))) LOOP
    EXECUTE IMMEDIATE 'SELECT COUNT(*) FROM stg_kiva_loans WHERE ' || c.col
                      || ' IS NOT NULL AND VALIDATE_CONVERSION(' || c.col || ' AS NUMBER) = 0' INTO v_rows;
    log_step(5, 'Values that cannot convert to NUMBER: ' || c.col, v_rows);
    IF v_rows > 0 THEN
      RAISE_APPLICATION_ERROR(-20011, 'Bad numbers in ' || c.col);
    END IF;
  END LOOP;
  FOR c IN (SELECT column_value AS col
              FROM TABLE(sys.odcivarchar2list('posted_time','disbursed_time','funded_time'))) LOOP
    EXECUTE IMMEDIATE 'SELECT COUNT(*) FROM stg_kiva_loans WHERE ' || c.col
                      || ' IS NOT NULL AND VALIDATE_CONVERSION(SUBSTR(' || c.col
                      || ',1,19) AS DATE, ''YYYY-MM-DD HH24:MI:SS'') = 0' INTO v_rows;
    log_step(5, 'Values that cannot convert to DATE: ' || c.col, v_rows);
    IF v_rows > 0 THEN
      RAISE_APPLICATION_ERROR(-20012, 'Bad dates in ' || c.col);
    END IF;
  END LOOP;
  COMMIT;
END;
/

-- Result (screenshot): how many rows each step changed
SELECT step_no, step_name, rows_changed FROM stg_clean_log ORDER BY step_no, logged_at;
