-- Non-SQL*Plus uses of SET in Oracle (PL)SQL
UPDATE my_table p
SET VALUE(p) = (SELECT VALUE(q)
                FROM other_table q
                WHERE p.abc = q.abc)
WHERE p.abc = 1
;
SET TRANSACTION READ ONLY;
SET CONSTRAINT ALL IMMEDIATE;
SET CONSTRAINTS ALL DEFERRED;
SET ROLE role_name;
GRANT 
SET CONTAINER TO test_user
;
ALTER TABLE my_table
SET UNUSED COLUMN abc
;
ALTER TABLE my_table
SET PARTITIONING AUTOMATIC
;
ALTER TABLE my_table
SET STORE IN (ts1, ts2)
;
ALTER TABLE my_table
SET INTERVAL (NUMTOYMINTERVAL(1, 'MONTH'))
;
ALTER TABLE my_table
SET SUBPARTITION TEMPLATE (SUBPARTITION sp1)
;
ALTER SESSION
SET EVENTS '10046 trace name context forever, level 12'
;
ALTER SESSION
SET NLS_DATE_FORMAT = 'YYYY-MM-DD HH24:MI:SS'
;
ALTER SYSTEM
SET EVENTS '10949 trace name context forever, level 1'
;
ALTER SYSTEM
SET ENCRYPTION WALLET OPEN IDENTIFIED BY "password"
;
ALTER SYSTEM
SET ENCRYPTION WALLET CLOSE IDENTIFIED BY "password"
;
ALTER SYSTEM
SET ENCRYPTION KEY IDENTIFIED BY "password"
;
ALTER DATABASE
SET DEFAULT BIGFILE TABLESPACE
;
ALTER DATABASE
SET DEFAULT SMALLFILE TABLESPACE
;
ALTER DATABASE
SET STANDBY NOLOGGING FOR LOAD PERFORMANCE
;
ALTER DATABASE
SET STANDBY NOLOGGING FOR DATA AVAILABILITY
;
ALTER DATABASE
SET TIME_ZONE = '+02:00'
;
ALTER PLUGGABLE DATABASE app_root
SET PATCH 1
;
ALTER PLUGGABLE DATABASE app_root
SET VERSION '1.0'
;
ALTER PLUGGABLE DATABASE app_root
SET COMPATIBILITY VERSION '1.0'
;
ALTER PLUGGABLE DATABASE app_root
SET CONTAINER_MAP = 'app_map'
;
ALTER PLUGGABLE DATABASE app_root
SET STANDBY NOLOGGING FOR DATA AVAILABILITY
;
ALTER FLASHBACK ARCHIVE fba1
SET DEFAULT
;
ALTER USER test_user
SET CONTAINER_DATA = ALL
;
ALTER DISKGROUP data
SET ATTRIBUTE 'compatible.asm' = '19.0'
;
ANALYZE TABLE my_table
SET DANGLING TO NULL
;
SELECT abc
FROM my_table
START WITH abc = 1
CONNECT BY PRIOR abc = def
SEARCH DEPTH FIRST BY abc
SET order1
CYCLE abc
SET is_cycle TO 'Y' DEFAULT 'N'
;
CREATE TABLESPACE
SET my_ts_set
;
ALTER TABLESPACE
SET my_ts_set FORCE LOGGING
;
DROP TABLESPACE
SET my_ts_set
;

-- SQL*Plus SET commands without leading whitespace.
SET SERVEROUTPUT ON SIZE UNLIMITED
SET LINESIZE 200
SET DEFINE OFF
SET COLSEP ','
SET SQLPROMPT '_user> '
SET MARKUP HTML ON TABLE "border=1"
set timing on
-- same as above with leading whitespace
SET SERVEROUTPUT ON SIZE UNLIMITED
 SET LINESIZE 200
  SET DEFINE OFF
SET COLSEP ','
	SET SQLPROMPT '_user> '
		SET MARKUP HTML ON TABLE "border=1"
			set timing on

-- non-SQL*Plus SET statements without trailing whitespace
SET TRANSACTION READ ONLY;
SET CONSTRAINTS ALL IMMEDIATE;
SET ROLE role_name;
UPDATE my_table
SET abc = xyz
WHERE abc = 1
;
-- same as above with trailing whitespace
SET  TRANSACTION READ ONLY;
SET   CONSTRAINTS ALL IMMEDIATE;
SET 	ROLE role_name;
UPDATE my_table
SET  abc = xyz
WHERE abc = 1
;

-- Multi-line UPDATE / MERGE with a column-0 SET clause.
UPDATE my_table t
SET t.abc = xyz
WHERE t.abc = 1
;

UPDATE my_table
SET (abc, def) = (SELECT 1, 2 FROM dual)
WHERE abc = 1
;

UPDATE my_table
SET ROW = l_rec
WHERE abc = 1
;

UPDATE my_table
SET
    abc = xyz
WHERE abc = 1
;

UPDATE my_table
SET abc
    = xyz
WHERE abc = 1
;

UPDATE my_table
SET "My Col" = xyz
WHERE abc = 1
;

UPDATE (SELECT abc, def FROM my_table WHERE abc = 1)
SET abc = xyz
;

MERGE INTO my_table t
USING (
    SELECT 1 AS abc, 2 AS def FROM dual
) q
ON (t.abc = q.abc)
WHEN MATCHED THEN UPDATE
SET abc = q.abc
    , def = q.def
;

MERGE INTO my_table t
USING (
    SELECT 1 AS abc FROM dual
) q
ON (t.abc = q.abc)
WHEN MATCHED THEN UPDATE
SET t.abc = q.abc
;

MERGE INTO my_table t
USING (
    SELECT 1 AS abc, 2 AS def FROM dual
) q
ON (t.abc = q.abc)
WHEN MATCHED THEN UPDATE
SET (abc, def) = (q.abc, q.def)
;

MERGE INTO my_table t
USING (
    SELECT 1 AS abc FROM dual
) q
ON (t.abc = q.abc)
WHEN MATCHED THEN UPDATE
SET ROW = l_rec
;

MERGE INTO my_table t
USING (
    SELECT 1 AS abc FROM dual
) q
ON (t.abc = q.abc)
WHEN MATCHED THEN UPDATE
SET
    abc = q.abc
;

MERGE INTO my_table t
USING (
    SELECT 1 AS abc FROM dual
) q
ON (t.abc = q.abc)
WHEN MATCHED THEN UPDATE
SET abc
    = q.abc
;

-- Documented SQL*Plus SET abbreviations, indented and lowercase forms.
SET pages 0
SET pagesize 0
SET serverout on
  SET SERVEROUTPUT ON
	set timing on

-- Bare SET with trailing whitespace is SQL (UPDATE/MERGE), not SQL*Plus.
UPDATE my_table
SET   
    abc = xyz
WHERE abc = 1
;

-- A column named like a SQL*Plus setting is SQL when assigned a value.
UPDATE my_table
SET time = SYSDATE
WHERE abc = 1
;

UPDATE my_table
SET time
    = SYSDATE
WHERE abc = 1
;

-- Known remaining misses, recorded as expected exceptions rather than as
-- intended SQL*Plus highlighting:
--   SET NULL =
--   SET COLSEP =
--   SET &var ON
--   unknown settings such as SET NOTASETTING ON
SET NULL =
SET COLSEP =
SET &var ON
SET NOTASETTING ON

-- SQL*Plus-looking text inside quoted strings must stay string literals,
-- including continuation lines that themselves start with SET/PROMPT/@/REM.
SELECT 'SET serveroutput on' AS s_set,
       'PROMPT hello' AS s_prompt,
       '@script.sql' AS s_at,
       'DEFINE x = 1' AS s_define,
       'REM note' AS s_rem,
       'WHENEVER SQLERROR EXIT' AS s_whenever,
       'SET pagesize 0' AS s_pages
FROM dual
;

SELECT q'[SET serveroutput on]' AS q_set,
       q'{PROMPT hello}' AS q_prompt,
       q'[@script.sql]' AS q_at,
       q'{DEFINE x = 1}' AS q_define,
       q'[REM note]' AS q_rem,
       q'{WHENEVER SQLERROR EXIT}' AS q_whenever,
       q'[SET pagesize 0]' AS q_pages
FROM dual
;

UPDATE my_table
SET abc = 'upd_prefix
SET pages 0
PROMPT upd_prompt
@upd_script.sql
DEFINE x = 1
REM upd_note
WHENEVER SQLERROR EXIT
SET pagesize 0
    SET pages 0
upd_suffix'
WHERE abc = 1
;

UPDATE my_table
SET abc = q'[upd_q_prefix
SET pages 0
PROMPT upd_q_prompt
@upd_q_script.sql
    SET pagesize 0
upd_q_suffix]'
WHERE abc = 1
;

INSERT INTO my_table (abc) VALUES ('ins_prefix
SET pages 0
PROMPT ins_prompt
@ins_script.sql
DEFINE x = 1
REM ins_note
ins_suffix')
;

INSERT INTO my_table (abc) VALUES (q'{ins_q_prefix
SET pages 0
PROMPT ins_q_prompt
@ins_q_script.sql
    PROMPT ins_q_indented
ins_q_suffix}')
;

SELECT 'sel_prefix
SET pages 0
PROMPT sel_prompt
@sel_script.sql
DEFINE x = 1
REM sel_note
WHENEVER SQLERROR EXIT
    SET pages 0
sel_suffix' AS s_multi
FROM dual
;

SELECT q'{sel_q_prefix
SET pages 0
PROMPT sel_q_prompt
@sel_q_script.sql
sel_q_suffix}' AS q_multi
FROM dual
;

BEGIN
    dbms_output.put_line('pls_prefix
SET pages 0
PROMPT pls_prompt
@pls_script.sql
DEFINE x = 1
REM pls_note
WHENEVER SQLERROR EXIT
SET pagesize 0
    SET pages 0
pls_suffix');
    dbms_output.put_line(q'[pls_q_prefix
SET pages 0
PROMPT pls_q_prompt
@pls_q_script.sql
pls_q_suffix]');
    EXECUTE IMMEDIATE 'imm_prefix
SET pages 0
PROMPT imm_prompt
@imm_script.sql
imm_suffix';
    EXECUTE IMMEDIATE q'{imm_q_prefix
SET pages 0
PROMPT imm_q_prompt
@imm_q_script.sql
    SET pagesize 0
imm_q_suffix}';
END;
/

