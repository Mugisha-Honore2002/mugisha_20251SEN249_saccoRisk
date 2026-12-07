-- Name: Mugisha Honore
-- Student ID: 20251SEN249
-- Group: B
-- Project: SACCO Micro-Loan Repayment and Arrears Early-Warning Monitor
-- Phase III, Task 3: tablespaces, defaults and quotas for the admin user.
-- RUN AS: SYSDBA, in SQL*Plus.

-- Settings for this server (the PDB's own datafile folder, with the final slash).
-- ============================================================================
-- ----------------------------------------------------------------------------
DEFINE grp = b
-- ----------------------------------------------------------------------------
DEFINE ts_dir  = 'C:\ORACLE19C\ORADATA\ORCL\B_20251SEN249_MUGISHA_SACCO_DB\'
DEFINE pdb_name = &grp._20251sen249_mugisha_sacco_db

SET DEFINE ON
SET VERIFY OFF
SET LINESIZE 160
SET PAGESIZE 50
COL name FORMAT A34
COL container FORMAT A34
COL username FORMAT A15
COL now FORMAT A19
COL contents FORMAT A10
COL status FORMAT A8
COL tablespace_name FORMAT A15
COL default_tablespace FORMAT A18
COL temporary_tablespace FORMAT A20
COL max_bytes FORMAT 999,999,999,999

ALTER SESSION SET CONTAINER = &pdb_name;
SHOW CON_NAME

CREATE TABLESPACE sacco_data
  DATAFILE '&ts_dir.sacco_data01.dbf' SIZE 100M
  AUTOEXTEND ON NEXT 10M MAXSIZE 1G;

CREATE TABLESPACE sacco_idx
  DATAFILE '&ts_dir.sacco_idx01.dbf' SIZE 50M
  AUTOEXTEND ON NEXT 10M MAXSIZE 500M;

CREATE TEMPORARY TABLESPACE sacco_temp
  TEMPFILE '&ts_dir.sacco_temp01.dbf' SIZE 50M
  AUTOEXTEND ON NEXT 10M MAXSIZE 500M;

-- Admin user: data tablespace is the default, temp tablespace is the temporary one,
-- unlimited quota on the data and index tablespaces.
ALTER USER mugisha_admin
  DEFAULT TABLESPACE sacco_data
  TEMPORARY TABLESPACE sacco_temp
  QUOTA UNLIMITED ON sacco_data
  QUOTA UNLIMITED ON sacco_idx;

-- Check (screenshot these). A max_bytes of -1 means unlimited quota.
SELECT tablespace_name, contents, status FROM dba_tablespaces
 WHERE tablespace_name LIKE 'SACCO%';
SELECT username, default_tablespace, temporary_tablespace
  FROM dba_users WHERE username = 'MUGISHA_ADMIN';
SELECT tablespace_name, max_bytes FROM dba_ts_quotas WHERE username = 'MUGISHA_ADMIN';

-- Screenshot stamp: shows the container, user and time in the same capture
SELECT SYS_CONTEXT('USERENV','CON_NAME') AS container, USER AS username,
       TO_CHAR(SYSDATE,'YYYY-MM-DD HH24:MI:SS') AS now
  FROM dual;