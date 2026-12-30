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

-- Highlighting after the cases above must still be active.
SELECT abc FROM my_table WHERE abc = 1;
