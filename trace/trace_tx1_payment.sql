-- Name: Mugisha Honore
-- Student ID: 20251SEN249
-- Group: B
-- Project: SACCO Micro-Loan Repayment and Arrears Early-Warning Monitor
-- Phase VI, task 5, TRANSACTION 1: one payment (a short, typical transaction).
-- RUN AS mugisha_admin in a FRESH connection (disconnect and reconnect first, so this session writes its own trace file).
-- Run this whole file with F5. Then copy the file name it prints and format it with TKPROF (see trace/README.md).

ALTER SESSION SET TRACEFILE_IDENTIFIER = 'phase6_tx1';
EXEC DBMS_MONITOR.SESSION_TRACE_ENABLE(waits => TRUE, binds => FALSE);

DECLARE
  v_sched      repayment_schedule.schedule_id%TYPE;
  v_remaining  NUMBER;
BEGIN
  SELECT MIN(schedule_id) INTO v_sched FROM repayment_schedule WHERE status = 'OVERDUE';
  SELECT amount_due - NVL((SELECT SUM(amount_paid) FROM repayment WHERE schedule_id = v_sched), 0)
    INTO v_remaining FROM repayment_schedule WHERE schedule_id = v_sched;
  prc_record_repayment(v_sched, v_remaining, DATE '2014-07-30');
  ROLLBACK;
END;
/

EXEC DBMS_MONITOR.SESSION_TRACE_DISABLE;

SELECT value AS trace_file FROM v$diag_info WHERE name = 'Default Trace File';
