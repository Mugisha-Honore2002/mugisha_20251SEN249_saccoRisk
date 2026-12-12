<!--
Name: Mugisha Honore | Student ID: 20251SEN249 | Group: B
Project: SACCO Micro-Loan Repayment and Arrears Early-Warning Monitor
Phase VI, task 5: how the two transactions were traced and formatted.
-->
# SQL Trace and TKPROF

1. Connect as `mugisha_admin`, run `trace_tx1_payment.sql` (F5). It prints the path of the trace file.
2. **Disconnect and reconnect**, then run `trace_tx2_arrears.sql`. It prints the second path.
3. Open **Command Prompt** in the repository folder and format each trace file (replace the two paths):

```
"C:\Oracle19c\WINDOWS.X64_193000_db_home\bin\tkprof.exe" "<path of tx1 trace file>" trace\tkprof_tx1_payment.txt sys=no sort=prsela,exeela,fchela waits=yes
"C:\Oracle19c\WINDOWS.X64_193000_db_home\bin\tkprof.exe" "<path of tx2 trace file>" trace\tkprof_tx2_arrears.txt sys=no sort=prsela,exeela,fchela waits=yes
```

4. The two `tkprof_*.txt` files in this folder are the deliverable. Compare them for the report:
   `parse`, `execute` and `fetch` rows (count, cpu, elapsed) of the statements with the most time, the total
   number of recursive and user statements, and the effect of the audit triggers.
