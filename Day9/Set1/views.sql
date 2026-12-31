
CREATE DATABASE IF NOT EXISTS retail_business_rules;
USE retail_business_rules;

DROP VIEW IF EXISTS vw_order_summary;
DROP VIEW IF EXISTS vw_low_stock;

DROP TABLE IF EXISTS order_items;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS suppliers;

CREATE TABLE suppliers (
    supplier_id INT PRIMARY KEY,
    supplier_name VARCHAR(100),
    supplier_phone VARCHAR(15)
) ENGINE=InnoDB;

CREATE TABLE products (
    product_id INT PRIMARY KEY,
    product_name VARCHAR(100),
    supplier_id INT,
    cost_price DECIMAL(10,2),
    selling_price DECIMAL(10,2),
    stock_quantity INT,
    reorder_level INT,
    FOREIGN KEY (supplier_id) REFERENCES suppliers(supplier_id)
) ENGINE=InnoDB;

CREATE TABLE orders (
    order_id INT PRIMARY KEY,
    customer_name VARCHAR(100),
    order_date DATE,
    order_status VARCHAR(20)
) ENGINE=InnoDB;

CREATE TABLE order_items (
    order_item_id INT PRIMARY KEY AUTO_INCREMENT,
    order_id INT,
    product_id INT,
    quantity INT,
    unit_price DECIMAL(10,2),
    FOREIGN KEY (order_id) REFERENCES orders(order_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
) ENGINE=InnoDB;

INSERT INTO suppliers VALUES
(1, 'ABC Traders', '9876543210'),
(2, 'Global Electronics', '9876543211'),
(3, 'City Distributors', '9876543212');

INSERT INTO products VALUES
(1, 'Mouse', 1, 300, 500, 20, 10),
(2, 'Keyboard', 1, 600, 1000, 8, 10),
(3, 'Monitor', 2, 6000, 8000, 5, 6),
(4, 'Webcam', 2, 1500, 2500, 15, 5),
(5, 'USB Hub', 3, 400, 700, 4, 8);

INSERT INTO orders VALUES
(101, 'Arun', '2026-12-20', 'PAID'),
(102, 'Priya', '2026-12-25', 'PENDING'),
(103, 'Kavin', '2026-12-26', 'PENDING'),
(104, 'Divya', '2026-12-27', 'PAID'),
(105, 'Rahul', '2026-12-28', 'PENDING');

INSERT INTO order_items
(order_id, product_id, quantity, unit_price)
VALUES
(101, 1, 2, 500),
(101, 2, 1, 1000),
(102, 3, 1, 8000),
(103, 5, 2, 700),
(104, 4, 1, 2500),
(105, 1, 3, 500);



CREATE VIEW vw_order_summary AS
SELECT
    o.order_id,
    o.customer_name,
    o.order_date,
    o.order_status,
    SUM(oi.quantity) AS total_items,
    SUM(oi.quantity * oi.unit_price) AS order_amount
FROM orders o
JOIN order_items oi
ON o.order_id = oi.order_id
GROUP BY
    o.order_id,
    o.customer_name,
    o.order_date,
    o.order_status;

SELECT * FROM vw_order_summary;

/*
OUTPUT

+----------+--------------+------------+-------------+-------------+--------------+
| order_id | customer_name| order_date | order_status| total_items | order_amount |
+----------+--------------+------------+-------------+-------------+--------------+
|      101 | Arun         | 2026-12-20 | PAID        |           3 |      2000.00 |
|      102 | Priya        | 2026-12-25 | PENDING     |           1 |      8000.00 |
|      103 | Kavin        | 2026-12-26 | PENDING     |           2 |      1400.00 |
|      104 | Divya        | 2026-12-27 | PAID        |           1 |      2500.00 |
|      105 | Rahul        | 2026-12-28 | PENDING     |           3 |      1500.00 |
+----------+--------------+------------+-------------+-------------+--------------+
5 rows in set
*/


CREATE VIEW vw_low_stock AS
SELECT
    product_id,
    product_name,
    stock_quantity,
    reorder_level
FROM products
WHERE stock_quantity < reorder_level;

SELECT * FROM vw_low_stock;

/*
OUTPUT

+------------+--------------+----------------+--------------+
| product_id | product_name | stock_quantity | reorder_level|
+------------+--------------+----------------+--------------+
|          2 | Keyboard     |              8 |           10 |
|          3 | Monitor      |              5 |            6 |
|          5 | USB Hub      |              4 |            8 |
+------------+--------------+----------------+--------------+
3 rows in set
*/


CREATE OR REPLACE VIEW vw_available_products AS
SELECT
    product_id,
    product_name,
    stock_quantity,
    selling_price
FROM products
WHERE stock_quantity > 0
WITH CHECK OPTION;


UPDATE vw_available_products
SET stock_quantity = 12
WHERE product_id = 2;

SELECT * FROM vw_available_products
WHERE product_id = 2;

/*
OUTPUT

+------------+--------------+----------------+---------------+
| product_id | product_name | stock_quantity | selling_price |
+------------+--------------+----------------+---------------+
|          2 | Keyboard     |             12 |       1000.00 |
+------------+--------------+----------------+---------------+
1 row in set
*/


UPDATE vw_available_products
SET stock_quantity = 0
WHERE product_id = 2;
