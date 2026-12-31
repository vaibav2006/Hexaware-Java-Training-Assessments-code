
USE retail_business_rules;


DROP TABLE IF EXISTS order_followups;

CREATE TABLE order_followups (
    followup_id INT PRIMARY KEY AUTO_INCREMENT,
    order_id INT NOT NULL UNIQUE,
    followup_date DATE,
    remarks VARCHAR(200),
    FOREIGN KEY (order_id) REFERENCES orders(order_id)
) ENGINE=InnoDB;


DROP PROCEDURE IF EXISTS sp_pending_order_cursor;

DELIMITER //

CREATE PROCEDURE sp_pending_order_cursor(
    IN p_report_date DATE
)
BEGIN
    DECLARE v_order_id INT;
    DECLARE v_done INT DEFAULT 0;

    DECLARE order_cursor CURSOR FOR
        SELECT order_id
        FROM orders
        WHERE order_status = 'PENDING'
        AND DATEDIFF(p_report_date, order_date) > 3;

    DECLARE CONTINUE HANDLER FOR NOT FOUND
        SET v_done = 1;

    OPEN order_cursor;

    read_loop: LOOP

        FETCH order_cursor INTO v_order_id;

        IF v_done = 1 THEN
            LEAVE read_loop;
        END IF;

        INSERT INTO order_followups
        (order_id, followup_date, remarks)
        VALUES
        (v_order_id, p_report_date, 'Follow up required for pending order');

    END LOOP;

    CLOSE order_cursor;
END //

DELIMITER ;


CALL sp_pending_order_cursor('2026-12-31');

SELECT * FROM order_followups ORDER BY order_id;

/*
OUTPUT - CURSOR

+-------------+----------+--------------+-------------------------------------------+
| followup_id | order_id | followup_date| remarks                                   |
+-------------+----------+--------------+-------------------------------------------+
|           1 |      102 | 2026-12-31   | Follow up required for pending order      |
|           2 |      103 | 2026-12-31   | Follow up required for pending order      |
+-------------+----------+--------------+-------------------------------------------+
2 rows in set
*/


DELETE FROM order_followups;

INSERT INTO order_followups
(order_id, followup_date, remarks)
SELECT
    order_id,
    '2026-12-31',
    'Follow up required for pending order'
FROM orders
WHERE order_status = 'PENDING'
AND DATEDIFF('2026-12-31', order_date) > 3;

SELECT * FROM order_followups ORDER BY order_id;

/*
OUTPUT - SET-BASED METHOD

+-------------+----------+--------------+-------------------------------------------+
| followup_id | order_id | followup_date| remarks                                   |
+-------------+----------+--------------+-------------------------------------------+
|           3 |      102 | 2026-12-31   | Follow up required for pending order      |
|           4 |      103 | 2026-12-31   | Follow up required for pending order      |
+-------------+----------+--------------+-------------------------------------------+
2 rows in set
*/

/*
CURSOR VS SET-BASED COMPARISON:

A cursor processes records one by one using OPEN, FETCH and CLOSE,
whereas a set-based statement processes multiple records together.
A cursor requires more code and is generally slower for large datasets.
A set-based statement is shorter, simpler and usually faster.
Cursors are useful when individual row processing is required,
while set-based statements are preferred for bulk operations.
*/
