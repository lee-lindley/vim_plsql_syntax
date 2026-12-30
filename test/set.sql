-- SQL*Plus SET commands.
SET SERVEROUTPUT ON SIZE UNLIMITED
SET LINESIZE 200
SET DEFINE OFF
SET COLSEP ','
SET SQLPROMPT '_user> '
SET MARKUP HTML ON TABLE "border=1"
set timing on
-- same as above w/ LEADING WHITESPACE
SET SERVEROUTPUT ON SIZE UNLIMITED
 SET LINESIZE 200
  SET DEFINE OFF
SET COLSEP ','
	SET SQLPROMPT '_user> '
		SET MARKUP HTML ON TABLE "border=1"
			set timing on

-- SQL SET statements, not SQL*Plus.
SET TRANSACTION READ ONLY;
SET CONSTRAINTS ALL IMMEDIATE;
SET ROLE role_name;
UPDATE my_table
SET abc = xyz
WHERE abc = 1
;
-- same as above w/ TRAILING WHITESPACE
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

