-- Name: Mugisha Honore
-- Student ID: 20251SEN249
-- Group: B
-- Project: SACCO Micro-Loan Repayment and Arrears Early-Warning Monitor
-- Phase III, Task 1: create the pluggable database and save its state.
-- RUN AS: SYSDBA, connected to the container (CDB$ROOT), in SQL*Plus or SQLcl.
-- NEEDS: Oracle 12.1.0.2 or later with multitenant (CDB). Not possible on a non-CDB database.
-- DRAFT: not tested on my server.

-- ===========================================================================

SET DEFINE ON
WHENEVER SQLERROR EXIT FAILURE ROLLBACK

-- ============================================================================
-- ----------------------------------------------------------------------------
DEFINE grp = b
-- ----------------------------------------------------------------------------
-- Folders of the seed PDB files. Find the seed folder with:
--   SELECT name FROM v$datafile WHERE con_id = 2;
-- Copy the folder part only, KEEP the quotes (they are needed when the path has spaces),
-- and end it with the slash. Example (Windows):

DEFINE seed_dir = 'C:\ORACLE19C\ORADATA\ORCL\PDBSEED\'
DEFINE new_dir  = 'C:\ORACLE19C\ORADATA\ORCL\B_20251SEN249_MUGISHA_SACCO_DB\'
-- ----------------------------------------------------------------------------
-- Group "b" + this pattern = exactly 30 characters (the maximum).
DEFINE pdb_name = &grp._20251sen249_mugisha_sacco_db

SHOW CON_NAME

-- Safety checks: right container, valid name, valid folders filled in.
BEGIN
  IF SYS_CONTEXT('USERENV','CON_NAME') <> 'CDB$ROOT' THEN
    RAISE_APPLICATION_ERROR(-20002, 'Connect to CDB$ROOT first. Current container: '
                            || SYS_CONTEXT('USERENV','CON_NAME'));
  END IF;
  IF LENGTH('&pdb_name') > 30 THEN
    RAISE_APPLICATION_ERROR(-20001, 'PDB name is longer than 30 characters: &pdb_name');
  END IF;
  IF NOT REGEXP_LIKE('&pdb_name', '^[a-z][a-z0-9_]*$') THEN
    RAISE_APPLICATION_ERROR(-20003, 'PDB name must be lowercase letters, digits and underscores, starting with a letter');
  END IF;
  IF INSTR('&seed_dir', '<') > 0 OR INSTR('&new_dir', '<') > 0 THEN
    RAISE_APPLICATION_ERROR(-20004, 'Fill in seed_dir and new_dir at the top of this script');
  END IF;
END;
/

-- Temporary local admin of the PDB (a PDB needs one at creation). The real project admin,
-- mugisha_admin, is created in 02_create_user.sql. pdb_setup can be dropped afterwards.
-- If your server uses Oracle Managed Files (SHOW PARAMETER db_create_file_dest is not empty),
-- delete the FILE_NAME_CONVERT line.
CREATE PLUGGABLE DATABASE &pdb_name
  ADMIN USER pdb_setup IDENTIFIED BY "Setup_2026_tmp"
  FILE_NAME_CONVERT = ('&seed_dir', '&new_dir');

-- Open it, then save the state so it opens automatically after a restart.
ALTER PLUGGABLE DATABASE &pdb_name OPEN;
ALTER PLUGGABLE DATABASE &pdb_name SAVE STATE;

-- Check (screenshot these)
SELECT name, open_mode FROM v$pdbs WHERE name = UPPER('&pdb_name');
SELECT con_name, state FROM dba_pdb_saved_states WHERE con_name = UPPER('&pdb_name');

-- Screenshot stamp: shows the container, user and time in the same capture
SELECT SYS_CONTEXT('USERENV','CON_NAME') AS container, USER AS username,
       TO_CHAR(SYSDATE,'YYYY-MM-DD HH24:MI:SS') AS now
  FROM dual;

-- TO REDO AFTER A FAILED ATTEMPT (uncomment, run once, then run this script again):
-- ALTER PLUGGABLE DATABASE &pdb_name CLOSE IMMEDIATE;
-- DROP PLUGGABLE DATABASE &pdb_name INCLUDING DATAFILES;