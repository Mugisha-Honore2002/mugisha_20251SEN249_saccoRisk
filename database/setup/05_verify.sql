-- Name: Mugisha Honore
-- Student ID: 20251SEN249
-- Group: B
-- Project: SACCO Micro-Loan Repayment and Arrears Early-Warning Monitor
-- Phase III: verification queries and EM Express port.
-- ============================================================================
-- ----------------------------------------------------------------------------
DEFINE grp = b
-- -----------------------------------------------------------------------------
DEFINE pdb_name = &grp._20251sen249_mugisha_sacco_db
SET DEFINE ON
SET LINESIZE 200
COL name FORMAT A45
COL file_name FORMAT A80

-- PART A. RUN AS SYSDBA in CDB$ROOT: PDB state
SELECT name, open_mode FROM v$pdbs WHERE name = UPPER('&pdb_name');
SELECT con_name, state FROM dba_pdb_saved_states WHERE con_name = UPPER('&pdb_name');

-- PART B. RUN AS mugisha_admin connected to the PDB: who and where am I
--   CONNECT mugisha_admin/mugisha@//localhost:1521/&pdb_name
SELECT SYS_CONTEXT('USERENV','CON_NAME') AS pdb, USER AS username,
       TO_CHAR(SYSDATE,'YYYY-MM-DD HH24:MI:SS') AS now
  FROM dual;

SELECT tablespace_name, ROUND(SUM(bytes)/1024/1024) AS size_mb,
       ROUND(SUM(maxbytes)/1024/1024) AS max_mb, MAX(autoextensible) AS autoextend
  FROM (SELECT tablespace_name, bytes, maxbytes, autoextensible FROM dba_data_files
        UNION ALL
        SELECT tablespace_name, bytes, maxbytes, autoextensible FROM dba_temp_files)
 WHERE tablespace_name LIKE 'SACCO%'
 GROUP BY tablespace_name;

SELECT username, default_tablespace, temporary_tablespace FROM user_users;
SELECT tablespace_name, max_bytes FROM user_ts_quotas;
SELECT * FROM user_role_privs;

-- PART C. EM EXPRESS: HTTPS port 5549 (55 + last two digits of the student ID, 49)
-- RUN AS SYSDBA, then open https://localhost:5549/em and log in as mugisha_admin.
-- The exact steps depend on your Oracle version. If this fails or EM Express does not exist
-- on your version, use SQL Developer's DBA panel and show the same information.
--   ALTER SESSION SET CONTAINER = &pdb_name;
--   EXEC DBMS_XDB_CONFIG.SETHTTPSPORT(5549);
--   SELECT DBMS_XDB_CONFIG.GETHTTPSPORT FROM dual;