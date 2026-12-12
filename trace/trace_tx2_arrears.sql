-- Name: Mugisha Honore
-- Student ID: 20251SEN249
-- Group: B
-- Project: SACCO Micro-Loan Repayment and Arrears Early-Warning Monitor
-- Phase VI, task 5, TRANSACTION 2: the arrears run over the whole portfolio (a long batch transaction).
-- RUN AS mugisha_admin in ANOTHER fresh connection (disconnect and reconnect after transaction 1).
-- Run this whole file with F5, then format the file it prints with TKPROF (see trace/README.md).

ALTER SESSION SET TRACEFILE_IDENTIFIER = 'phase6_tx2';
EXEC DBMS_MONITOR.SESSION_TRACE_ENABLE(waits => TRUE, binds => FALSE);

DECLARE
  v_flagged NUMBER;
BEGIN
  prc_flag_arrears(NULL, v_flagged);
  ROLLBACK;
END;
/

EXEC DBMS_MONITOR.SESSION_TRACE_DISABLE;

SELECT value AS trace_file FROM v$diag_info WHERE name = 'Default Trace File';
