
CREATE DATABASE IF NOT EXISTS retail_inventory_reservation;
USE retail_inventory_reservation;

DROP TABLE IF EXISTS order_items;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS categories;

CREATE TABLE categories (
    category_id INT PRIMARY KEY,
    category_name VARCHAR(50) NOT NULL
) ENGINE=InnoDB;

CREATE TABLE products (
    product_id INT PRIMARY KEY,
    product_name VARCHAR(100) NOT NULL,
    category_id INT,
    stock_quantity INT NOT NULL,
    price DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (category_id) REFERENCES categories(category_id),
    CHECK (stock_quantity >= 0),
    CHECK (price > 0)
) ENGINE=InnoDB;

CREATE TABLE orders (
    order_id INT PRIMARY KEY,
    customer_name VARCHAR(100) NOT NULL,
    order_date DATE NOT NULL,
    order_status VARCHAR(20) DEFAULT 'PLACED'
) ENGINE=InnoDB;

CREATE TABLE order_items (
    order_item_id INT PRIMARY KEY AUTO_INCREMENT,
    order_id INT,
    product_id INT,
    quantity INT NOT NULL,
    unit_price DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (order_id) REFERENCES orders(order_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id),
    CHECK (quantity > 0)
) ENGINE=InnoDB;

INSERT INTO categories VALUES
(1, 'Accessories'),
(2, 'Electronics');

INSERT INTO products VALUES
(1, 'Mouse', 1, 20, 500.00),
(2, 'Keyboard', 1, 15, 1000.00),
(3, 'USB Hub', 1, 10, 700.00),
(4, 'Monitor', 2, 8, 8000.00),
(5, 'Webcam', 2, 12, 2500.00),
(6, 'Laptop', 2, 5, 50000.00);

INSERT INTO orders VALUES
(101, 'Arun', '2026-11-05', 'PAID'),
(102, 'Priya', '2026-11-15', 'PAID'),
(103, 'Kavin', '2026-12-05', 'PAID'),
(104, 'Divya', '2026-12-15', 'PAID');

INSERT INTO order_items
(order_id, product_id, quantity, unit_price)
VALUES
(101, 1, 4, 500.00),
(101, 2, 2, 1000.00),
(101, 4, 1, 8000.00),
(101, 5, 3, 2500.00),
(101, 6, 1, 50000.00),
(102, 3, 5, 700.00),
(103, 1, 6, 500.00),
(103, 2, 3, 1000.00),
(103, 3, 2, 700.00),
(103, 4, 2, 8000.00),
(104, 5, 4, 2500.00),
(104, 6, 1, 50000.00);

-- TASK 1: Reserve stock and place an order

DELIMITER //

CREATE PROCEDURE reserve_order(
    IN p_order_id INT,
    IN p_customer_name VARCHAR(100),
    IN p_product1 INT,
    IN p_quantity1 INT,
    IN p_product2 INT,
    IN p_quantity2 INT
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

    IF p_quantity1 <= 0 OR p_quantity2 <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Quantity must be greater than zero';
    END IF;

    SELECT COUNT(*) INTO v_count
    FROM products
    WHERE product_id = p_product1;

    IF v_count = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'First product not found';
    END IF;

    SELECT COUNT(*) INTO v_count
    FROM products
    WHERE product_id = p_product2;

    IF v_count = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Second product not found';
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

    SELECT price INTO v_price1
    FROM products WHERE product_id = p_product1;

    SELECT price INTO v_price2
    FROM products WHERE product_id = p_product2;

    INSERT INTO orders
    VALUES (p_order_id, p_customer_name, '2026-12-28', 'PLACED');

    INSERT INTO order_items
    (order_id, product_id, quantity, unit_price)
    VALUES
    (p_order_id, p_product1, p_quantity1, v_price1),
    (p_order_id, p_product2, p_quantity2, v_price2);

    COMMIT;
END //

DELIMITER ;

-- Successful reservation

CALL reserve_order(105, 'Rahul', 1, 2, 2, 1);

SELECT product_id, product_name, stock_quantity
FROM products
ORDER BY product_id;

/*
OUTPUT

+------------+--------------+----------------+
| product_id | product_name | stock_quantity |
+------------+--------------+----------------+
|          1 | Mouse        |             18 |
|          2 | Keyboard     |             14 |
|          3 | USB Hub      |             10 |
|          4 | Monitor      |              8 |
|          5 | Webcam       |             12 |
|          6 | Laptop       |              5 |
+------------+--------------+----------------+
6 rows in set
*/

SELECT * FROM orders WHERE order_id = 105;

/*
OUTPUT

+----------+--------------+------------+-------------+
| order_id | customer_name| order_date | order_status|
+----------+--------------+------------+-------------+
|      105 | Rahul        | 2026-12-28 | PLACED      |
+----------+--------------+------------+-------------+
1 row in set
*/

SELECT order_id, product_id, quantity, unit_price
FROM order_items
WHERE order_id = 105;

/*
OUTPUT

+----------+------------+----------+------------+
| order_id | product_id | quantity | unit_price |
+----------+------------+----------+------------+
|      105 |          1 |        2 |     500.00 |
|      105 |          2 |        1 |    1000.00 |
+----------+------------+----------+------------+
2 rows in set
*/

-- Demonstrate rollback due to insufficient stock

CALL reserve_order(106, 'Meena', 3, 2, 4, 10);

/*
OUTPUT

ERROR: Insufficient stock for second product

The first stock update is rolled back.
No order with order_id 106 is inserted.
*/

SELECT product_id, product_name, stock_quantity
FROM products
WHERE product_id IN (3, 4);

/*
OUTPUT

+------------+--------------+----------------+
| product_id | product_name | stock_quantity |
+------------+--------------+----------------+
|          3 | USB Hub      |             10 |
|          4 | Monitor      |              8 |
+------------+--------------+----------------+
2 rows in set
*/

SELECT * FROM orders WHERE order_id = 106;

/*
OUTPUT

Empty set
*/

-- Release reserved stock when payment fails

DELIMITER //

CREATE PROCEDURE release_stock(IN p_order_id INT)
BEGIN
    DECLARE v_status VARCHAR(20);
    DECLARE v_count INT;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SELECT COUNT(*) INTO v_count
    FROM orders
    WHERE order_id = p_order_id;

    IF v_count = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Order not found';
    END IF;

    SELECT order_status INTO v_status
    FROM orders
    WHERE order_id = p_order_id
    FOR UPDATE;

    IF v_status <> 'PLACED' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Order cannot be cancelled';
    END IF;

    UPDATE products p
    JOIN (
        SELECT product_id, SUM(quantity) AS total_quantity
        FROM order_items
        WHERE order_id = p_order_id
        GROUP BY product_id
    ) oi ON p.product_id = oi.product_id
    SET p.stock_quantity = p.stock_quantity + oi.total_quantity;

    UPDATE orders
    SET order_status = 'PAYMENT_FAILED'
    WHERE order_id = p_order_id;

    COMMIT;
END //

DELIMITER ;

CALL release_stock(105);

SELECT product_id, product_name, stock_quantity
FROM products
WHERE product_id IN (1, 2);

/*
OUTPUT

+------------+--------------+----------------+
| product_id | product_name | stock_quantity |
+------------+--------------+----------------+
|          1 | Mouse        |             20 |
|          2 | Keyboard     |             15 |
+------------+--------------+----------------+
2 rows in set
*/

SELECT order_id, customer_name, order_status
FROM orders WHERE order_id = 105;

/*
OUTPUT

+----------+--------------+---------------+
| order_id | customer_name| order_status  |
+----------+--------------+---------------+
|      105 | Rahul        | PAYMENT_FAILED|
+----------+--------------+---------------+
1 row in set
*/

-- TASK 2: Products with stock below category average

SELECT
    p.product_id,
    p.product_name,
    c.category_name,
    p.stock_quantity
FROM products p
JOIN categories c
ON p.category_id = c.category_id
WHERE p.stock_quantity < (
    SELECT AVG(p2.stock_quantity)
    FROM products p2
    WHERE p2.category_id = p.category_id
)
ORDER BY c.category_name, p.product_id;

/*
OUTPUT

+------------+--------------+---------------+----------------+
| product_id | product_name | category_name | stock_quantity |
+------------+--------------+---------------+----------------+
|          3 | USB Hub      | Accessories   |             10 |
|          4 | Monitor      | Electronics   |              8 |
|          6 | Laptop       | Electronics   |              5 |
+------------+--------------+---------------+----------------+
3 rows in set
*/
