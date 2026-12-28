/* Highlighting regression cases for UPDATE used outside an UPDATE ... SET statement. 
   Normal highlighting should continue after each occurrence.
*/

-- SELECT ... FOR UPDATE
DECLARE
    l_abc my_table.abc%type;
    CURSOR c1 IS SELECT abc FROM my_table WHERE abc = 100 FOR UPDATE;
    CURSOR c2 IS SELECT abc FROM my_table WHERE abc = 100 FOR UPDATE OF abc;
    CURSOR c3 IS SELECT abc FROM my_table WHERE abc = 100 FOR UPDATE NOWAIT;
    CURSOR c4 IS SELECT abc FROM my_table WHERE abc = 100 FOR UPDATE WAIT 5;
    CURSOR c5 IS SELECT abc FROM my_table WHERE abc = 100 FOR UPDATE SKIP LOCKED;
    CURSOR c6 IS SELECT abc FROM my_table WHERE abc = 100 FOR UPDATE OF abc NOWAIT;
    CURSOR c7 IS SELECT abc FROM my_table WHERE abc = 100 FOR UPDATE OF abc SKIP LOCKED;
BEGIN
    SELECT abc INTO l_abc FROM my_table WHERE abc = 100 FOR UPDATE;
    SELECT abc INTO l_abc FROM my_table WHERE abc = 100 FOR UPDATE OF abc;
    SELECT abc INTO l_abc FROM my_table WHERE abc = 100 FOR UPDATE NOWAIT;
    SELECT abc INTO l_abc FROM my_table WHERE abc = 100 FOR UPDATE WAIT 5;
    SELECT abc INTO l_abc FROM my_table WHERE abc = 100 FOR UPDATE SKIP LOCKED;
    SELECT abc INTO l_abc FROM my_table WHERE abc = 100 FOR UPDATE OF abc NOWAIT;
    SELECT abc INTO l_abc FROM my_table WHERE abc = 100 FOR UPDATE OF abc SKIP LOCKED;
END;
/

-- User permissions.
GRANT UPDATE ON my_table TO test_user
;
GRANT UPDATE (abc) ON my_table TO test_user
;
GRANT UPDATE ANY TABLE TO test_user
;
REVOKE UPDATE ON my_table FROM test_user
;
REVOKE UPDATE ANY TABLE FROM test_user
;

-- Trigger event BEFORE UPDATE: followed by ON / OR / OF.
CREATE OR REPLACE TRIGGER test_trigger_1
BEFORE UPDATE ON my_table FOR EACH ROW
BEGIN NULL; END;
/

CREATE OR REPLACE TRIGGER test_trigger_2
BEFORE INSERT OR UPDATE ON my_table FOR EACH ROW
BEGIN NULL; END;
/

CREATE OR REPLACE TRIGGER test_trigger_3
BEFORE INSERT OR UPDATE OR DELETE ON my_table FOR EACH ROW
BEGIN NULL; END;
/

CREATE OR REPLACE TRIGGER test_trigger_4
BEFORE UPDATE OF abc ON my_table FOR EACH ROW
BEGIN NULL; END;
/

-- Additional DDL and non-DML statements that use UPDATE.
GRANT UPDATE ON my_table TO another_user;
GRANT UPDATE (abc, def) ON my_table TO another_user;
GRANT UPDATE ANY TABLE TO another_user;
REVOKE UPDATE ON my_table FROM another_user;
REVOKE UPDATE (abc, def) ON my_table FROM another_user;
REVOKE UPDATE ANY TABLE FROM another_user;

AUDIT UPDATE ON my_table;
AUDIT UPDATE ON my_table BY ACCESS;
AUDIT UPDATE ANY TABLE;
NOAUDIT UPDATE ON my_table;
NOAUDIT UPDATE ANY TABLE;

LOCK TABLE my_table IN SHARE UPDATE MODE;

CREATE OR REPLACE TRIGGER test_trigger_instead_of
INSTEAD OF UPDATE ON my_view
FOR EACH ROW
BEGIN
    UPDATE my_table
    SET abc = :NEW.abc
    WHERE id = :NEW.id;
END;
/

CREATE OR REPLACE TRIGGER test_trigger_after
AFTER UPDATE ON my_table
FOR EACH ROW
BEGIN NULL; END;
/

CREATE MATERIALIZED VIEW mv_my_table
REFRESH FAST ON COMMIT
FOR UPDATE
AS SELECT abc, def FROM my_table;

SELECT abc FROM my_table WHERE abc = 100 FOR UPDATE WAIT 5
/

BEGIN
    FOR r IN (SELECT abc FROM my_table WHERE abc = 100 FOR UPDATE SKIP LOCKED) LOOP
        NULL;
    END LOOP;
END;
/

-- Multi-line UPDATE / MERGE with a column-0 SET clause.
UPDATE my_table
SET abc = xyz
WHERE abc = 1
;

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

-- SQL SET statements, not SQL*Plus.
SET TRANSACTION READ ONLY;
SET CONSTRAINTS ALL IMMEDIATE;
SET ROLE role_name;

-- SQL*Plus SET commands.
SET SERVEROUTPUT ON SIZE UNLIMITED
SET LINESIZE 200
SET DEFINE OFF
SET COLSEP ','
SET SQLPROMPT '_user> '
SET MARKUP HTML ON TABLE "border=1"
set timing on

-- Highlighting after the cases above must still be active.
SELECT abc FROM my_table WHERE abc = 1;
