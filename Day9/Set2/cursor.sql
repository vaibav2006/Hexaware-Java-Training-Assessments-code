
USE insurance_premium_processing;

-- TASK 4 and 5: Cursor to process lapsed policies.

DROP PROCEDURE IF EXISTS sp_lapsed_policy_cursor;

DELIMITER //

CREATE PROCEDURE sp_lapsed_policy_cursor(
    IN p_report_date DATE,
    INOUT p_processed_count INT
)
BEGIN
    DECLARE v_policy_id INT;
    DECLARE v_done INT DEFAULT 0;

    DECLARE policy_cursor CURSOR FOR
        SELECT policy_id
        FROM policies
        WHERE policy_status = 'ACTIVE'
        AND premium_due_date < p_report_date;

    DECLARE CONTINUE HANDLER FOR NOT FOUND
        SET v_done = 1;

    OPEN policy_cursor;

    read_loop: LOOP

        FETCH policy_cursor INTO v_policy_id;

        IF v_done = 1 THEN
            LEAVE read_loop;
        END IF;

        UPDATE policies
        SET policy_status = 'LAPSED'
        WHERE policy_id = v_policy_id;

        INSERT INTO policy_audit
        (policy_id, action_description, action_date)
        VALUES
        (v_policy_id, 'Policy marked as LAPSED', p_report_date);

        SET p_processed_count = p_processed_count + 1;

    END LOOP;

    CLOSE policy_cursor;
END //

DELIMITER ;


SET @processed_count = 0;

CALL sp_lapsed_policy_cursor('2026-12-31', @processed_count);

SELECT @processed_count AS processed_policies;

/*
OUTPUT

+--------------------+
| processed_policies |
+--------------------+
|                  2 |
+--------------------+
1 row in set
*/

SELECT policy_id, policy_number, policy_status
FROM policies
ORDER BY policy_id;

/*
OUTPUT

+-----------+--------------+--------------+
| policy_id | policy_number| policy_status|
+-----------+--------------+--------------+
|       101 | POL1001      | LAPSED       |
|       102 | POL1002      | ACTIVE       |
|       103 | POL1003      | ACTIVE       |
|       104 | POL1004      | ACTIVE       |
|       105 | POL1005      | LAPSED       |
|       106 | POL1006      | ACTIVE       |
+-----------+--------------+--------------+
6 rows in set
*/

SELECT policy_id, action_description, action_date
FROM policy_audit
ORDER BY audit_id;

/*
OUTPUT

+-----------+-----------------------------+-------------+
| policy_id | action_description          | action_date |
+-----------+-----------------------------+-------------+
|       103 | Policy renewed successfully | 2026-12-31  |
|       101 | Policy marked as LAPSED     | 2026-12-31  |
|       105 | Policy marked as LAPSED     | 2026-12-31  |
+-----------+-----------------------------+-------------+
3 rows in set
*/

-- Rewrite using a set-based UPDATE.
-- Reset the two policies to demonstrate the same operation again.

UPDATE policies
SET policy_status = 'ACTIVE'
WHERE policy_id IN (101, 105);

DROP PROCEDURE IF EXISTS sp_lapsed_policy_set_based;

DELIMITER //

CREATE PROCEDURE sp_lapsed_policy_set_based(
    IN p_report_date DATE,
    INOUT p_processed_count INT
)
BEGIN
    DECLARE v_count INT;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SELECT COUNT(*) INTO v_count
    FROM policies
    WHERE policy_status = 'ACTIVE'
    AND premium_due_date < p_report_date;

    INSERT INTO policy_audit
    (policy_id, action_description, action_date)
    SELECT
        policy_id,
        'Policy marked as LAPSED using set-based method',
        p_report_date
    FROM policies
    WHERE policy_status = 'ACTIVE'
    AND premium_due_date < p_report_date;

    UPDATE policies
    SET policy_status = 'LAPSED'
    WHERE policy_status = 'ACTIVE'
    AND premium_due_date < p_report_date;

    SET p_processed_count = p_processed_count + v_count;

    COMMIT;
END //

DELIMITER ;

-- Execute set-based procedure

SET @processed_count = 0;

CALL sp_lapsed_policy_set_based('2026-12-31', @processed_count);

SELECT @processed_count AS processed_policies;

/*
OUTPUT

+--------------------+
| processed_policies |
+--------------------+
|                  2 |
+--------------------+
1 row in set
*/

SELECT policy_id, policy_number, policy_status
FROM policies
ORDER BY policy_id;

/*
OUTPUT

+-----------+--------------+--------------+
| policy_id | policy_number| policy_status|
+-----------+--------------+--------------+
|       101 | POL1001      | LAPSED       |
|       102 | POL1002      | ACTIVE       |
|       103 | POL1003      | ACTIVE       |
|       104 | POL1004      | ACTIVE       |
|       105 | POL1005      | LAPSED       |
|       106 | POL1006      | ACTIVE       |
+-----------+--------------+--------------+
6 rows in set
*/

-- CURSOR VS SET-BASED COMPARISON:

/*
A cursor processes policies one at a time using OPEN, FETCH and CLOSE,
whereas a set-based statement processes all matching policies together.
The cursor is useful when each policy needs individual processing,
but it requires more code and is generally slower for large datasets.
The set-based method uses INSERT ... SELECT and UPDATE statements,
making it shorter, simpler and usually faster. Both methods can update
policy status and create audit records, but set-based processing is
generally preferred for bulk database operations.
*/
