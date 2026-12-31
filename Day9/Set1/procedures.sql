
USE retail_business_rules;

DROP PROCEDURE IF EXISTS sp_place_order;

DELIMITER $$

CREATE PROCEDURE sp_place_order(
    IN p_order_id INT,
    IN p_customer_name VARCHAR(100),
    IN p_product1 INT,
    IN p_quantity1 INT,
    IN p_product2 INT,
    IN p_quantity2 INT,
    OUT p_order_number INT
)
BEGIN
    DECLARE v_price1 DECIMAL(10,2);
    DECLARE v_price2 DECIMAL(10,2);
    DECLARE v_count INT;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SET p_order_number = NULL;

    IF p_quantity1 <= 0 OR p_quantity2 <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Quantity must be greater than zero';
    END IF;

    SELECT COUNT(*) INTO v_count
    FROM products
    WHERE product_id = p_product1;

    IF v_count = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'First product does not exist';
    END IF;

    SELECT COUNT(*) INTO v_count
    FROM products
    WHERE product_id = p_product2;

    IF v_count = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Second product does not exist';
    END IF;

    UPDATE products
    SET stock_quantity = stock_quantity - p_quantity1
    WHERE product_id = p_product1
    AND stock_quantity >= p_quantity1;

    IF ROW_COUNT() = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Insufficient stock for first product';
    END IF;

    UPDATE products
    SET stock_quantity = stock_quantity - p_quantity2
    WHERE product_id = p_product2
    AND stock_quantity >= p_quantity2;

    IF ROW_COUNT() = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Insufficient stock for second product';
    END IF;

    SELECT selling_price INTO v_price1
    FROM products
    WHERE product_id = p_product1;

    SELECT selling_price INTO v_price2
    FROM products
    WHERE product_id = p_product2;

    INSERT INTO orders
    VALUES (p_order_id, p_customer_name, CURRENT_DATE, 'PENDING');

    INSERT INTO order_items
    (order_id, product_id, quantity, unit_price)
    VALUES
    (p_order_id, p_product1, p_quantity1, v_price1),
    (p_order_id, p_product2, p_quantity2, v_price2);

    SET p_order_number = p_order_id;

    COMMIT;
END $$

DELIMITER ;

SET @new_order_number = 0;

CALL sp_place_order(
    106,
    'Meena',
    1,
    2,
    4,
    1,
    @new_order_number
);

SELECT @new_order_number AS order_number;

/*
OUTPUT

+--------------+
| order_number |
+--------------+
|          106 |
+--------------+
1 row in set
*/

SELECT * FROM orders WHERE order_id = 106;

/*
OUTPUT

+----------+--------------+------------+-------------+
| order_id | customer_name| order_date | order_status|
+----------+--------------+------------+-------------+
|      106 | Meena        | 2026-12-31 | PENDING     |
+----------+--------------+------------+-------------+
1 row in set
*/


DROP FUNCTION IF EXISTS fn_order_total_with_tax;

DELIMITER //

CREATE FUNCTION fn_order_total_with_tax(
    p_subtotal DECIMAL(10,2)
)
RETURNS DECIMAL(12,2)
DETERMINISTIC
NO SQL
BEGIN
    RETURN p_subtotal + (p_subtotal * 0.18);
END //

DELIMITER ;

-- Use the function inside SELECT

SELECT
    order_id,
    customer_name,
    order_amount,
    fn_order_total_with_tax(order_amount) AS total_with_tax
FROM vw_order_summary
ORDER BY order_id;

/*
OUTPUT

+----------+--------------+--------------+----------------+
| order_id | customer_name| order_amount | total_with_tax |
+----------+--------------+--------------+----------------+
|      101 | Arun         |      2000.00 |        2360.00 |
|      102 | Priya        |      8000.00 |        9440.00 |
|      103 | Kavin        |      1400.00 |        1652.00 |
|      104 | Divya        |      2500.00 |        2950.00 |
|      105 | Rahul        |      1500.00 |        1770.00 |
+----------+--------------+--------------+----------------+
5 rows in set
*/

DROP PROCEDURE IF EXISTS sp_validate_stock;

DELIMITER //

CREATE PROCEDURE sp_validate_stock(
    IN p_product_id INT,
    IN p_quantity INT
)
BEGIN
    DECLARE v_stock INT;

    SELECT stock_quantity INTO v_stock
    FROM products
    WHERE product_id = p_product_id;

    IF p_quantity <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Quantity must be greater than zero';
    END IF;

    IF p_quantity > v_stock THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Business Error: Requested quantity exceeds available stock';
    END IF;

    SELECT 'Stock available' AS message;
END //

DELIMITER ;


CALL sp_validate_stock(1, 2);

/*
OUTPUT

+-----------------+
| message         |
+-----------------+
| Stock available |
+-----------------+
1 row in set
*/


CALL sp_validate_stock(3, 100);

/*
OUTPUT

ERROR 1644 (45000):
Business Error: Requested quantity exceeds available stock
*/
