-- Name: Mugisha Honore
-- Student ID: 20251SEN249
-- Group: B
-- Project: SACCO Micro-Loan Repayment and Arrears Early-Warning Monitor
-- Phase III, Task 4: archive log mode.
-- RUN AS: SYSDBA, connected to CDB$ROOT.  Only the CHECK part is run on the shared lab server.
--
-- Why archive logging cannot be enabled for a single PDB:
--   All PDBs of a container share one instance, one set of redo logs and the same control files.
--   Archiving copies those shared redo logs, and ARCHIVELOG mode is stored in the control file
--   of the whole container database. It is changed while the database is mounted, which needs
--   a restart of the entire CDB and therefore affects every PDB on the server.

SET VERIFY OFF
SET LINESIZE 160
SET PAGESIZE 50
COL name FORMAT A34
COL con_name FORMAT A34
COL container FORMAT A34
COL username FORMAT A15
COL now FORMAT A19
COL open_mode FORMAT A10
COL state FORMAT A8
COL tablespace_name FORMAT A15
COL default_tablespace FORMAT A18
COL temporary_tablespace FORMAT A20
COL grantee FORMAT A15
COL granted_role FORMAT A15
COL account_status FORMAT A15

-- CHECK (run this and take the screenshot)
SELECT name, log_mode FROM v$database;
ARCHIVE LOG LIST
SHOW PDBS
-- Screenshot stamp: shows the PDB name, user and time in the same capture
SELECT SYS_CONTEXT('USERENV','CON_NAME') AS container, USER AS username,
       TO_CHAR(SYSDATE,'YYYY-MM-DD HH24:MI:SS') AS now
  FROM dual;

-- ENABLE (steps for a private database only; DO NOT run on the shared lab server)
-- SHUTDOWN IMMEDIATE
-- STARTUP MOUNT
-- ALTER DATABASE ARCHIVELOG;
-- ALTER DATABASE OPEN;
-- ALTER PLUGGABLE DATABASE ALL OPEN;   -- PDBs with a saved state reopen on their own
-- SELECT log_mode FROM v$database;     -- should now say ARCHIVELOG