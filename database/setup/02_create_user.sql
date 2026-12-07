-- Name: Mugisha Honore
-- Student ID: 20251SEN249
-- Group: B
-- Project: SACCO Micro-Loan Repayment and Arrears Early-Warning Monitor
-- Phase III, Task 2: create the PDB admin user with the DBA role.
-- RUN AS: SYSDBA.
--
-- ============================================================================
-- ----------------------------------------------------------------------------
DEFINE grp = b
-- ----------------------------------------------------------------------------
DEFINE pdb_name = &grp._20251sen249_mugisha_sacco_db

SET DEFINE ON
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
ALTER SESSION SET CONTAINER = &pdb_name;
SHOW CON_NAME

-- Lab-only password (the course convention). Never use a weak password on a real system.
CREATE USER mugisha_admin IDENTIFIED BY mugisha;
GRANT DBA TO mugisha_admin;

-- Default and temporary tablespaces and the quotas are set in 03_tablespaces.sql,
-- after the tablespaces exist.

-- Check
SELECT username, account_status FROM dba_users WHERE username = 'MUGISHA_ADMIN';
SELECT grantee, granted_role FROM dba_role_privs WHERE grantee = 'MUGISHA_ADMIN';

-- Screenshot stamp: shows the PDB name, user and time in the same capture
SELECT SYS_CONTEXT('USERENV','CON_NAME') AS container, USER AS username,
       TO_CHAR(SYSDATE,'YYYY-MM-DD HH24:MI:SS') AS now
  FROM dual;

-- Connect as the new user for the screenshot (SQL*Plus; service name = PDB name):
--   CONNECT mugisha_admin/mugisha@//localhost:1521/&pdb_name
--   SHOW USER
--   SHOW CON_NAME