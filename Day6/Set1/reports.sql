USE retail_sales;
CREATE TABLE customers (
    customer_id INT PRIMARY KEY,
    customer_name VARCHAR(100) NOT NULL,
    city VARCHAR(50) NOT NULL,
    email VARCHAR(100) UNIQUE
);


-- 3. CREATE PRODUCTS TABLE

CREATE TABLE products (
    product_id INT PRIMARY KEY,
    product_name VARCHAR(100) NOT NULL,
    category VARCHAR(50) NOT NULL,
    price DECIMAL(10,2) NOT NULL
);


-- 4. CREATE ORDERS TABLE

CREATE TABLE orders (
    order_id INT PRIMARY KEY,
    customer_id INT NOT NULL,
    order_date DATE NOT NULL,
    FOREIGN KEY (customer_id)
        REFERENCES customers(customer_id)
);


-- 5. CREATE ORDER_ITEMS TABLE

CREATE TABLE order_items (
    item_id INT PRIMARY KEY,
    order_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity INT NOT NULL,
    unit_price DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (order_id)
        REFERENCES orders(order_id),
    FOREIGN KEY (product_id)
        REFERENCES products(product_id)
);


-- 6. CREATE PAYMENTS TABLE

CREATE TABLE payments (
    payment_id INT PRIMARY KEY,
    order_id INT NOT NULL UNIQUE,
    payment_amount DECIMAL(10,2) NOT NULL,
    payment_date DATE,
    payment_status VARCHAR(20) DEFAULT 'PAID',
    FOREIGN KEY (order_id)
        REFERENCES orders(order_id)
);


-- 7. INSERT CUSTOMERS

INSERT INTO customers VALUES
(1, 'Arun', 'Madurai', 'arun@gmail.com'),
(2, 'Priya', 'Chennai', 'priya@gmail.com'),
(3, 'Kavin', 'Madurai', 'kavin@gmail.com'),
(4, 'Divya', 'Trichy', 'divya@gmail.com'),
(5, 'Rahul', 'Chennai', 'rahul@gmail.com');


-- 8. INSERT PRODUCTS

INSERT INTO products VALUES
(1, 'Mouse', 'Electronics', 500),
(2, 'Keyboard', 'Electronics', 1000),
(3, 'Rice', 'Grocery', 800),
(4, 'Chair', 'Furniture', 3000),
(5, 'Bottle', 'Grocery', 200);


-- 9. INSERT ORDERS

INSERT INTO orders VALUES
(101, 1, '2026-11-01'),
(102, 1, '2026-11-05'),
(103, 2, '2026-11-05'),
(104, 2, '2026-12-01'),
(105, 3, '2026-12-02'),
(106, 4, '2026-12-02'),
(107, 1, '2026-12-10'),
(108, 3, '2026-12-10'),
(109, 1, '2026-12-15');


-- 10. INSERT ORDER ITEMS

INSERT INTO order_items VALUES
(1, 101, 1, 2, 500),
(2, 102, 2, 1, 1000),
(3, 102, 3, 1, 800),
(4, 103, 4, 1, 3000),
(5, 104, 1, 1, 500),
(6, 105, 3, 2, 800),
(7, 106, 4, 1, 3000),
(8, 107, 2, 2, 1000),
(9, 108, 5, 3, 200),
(10, 109, 4, 1, 3000);


-- 11. INSERT PAYMENTS

INSERT INTO payments VALUES
(1, 101, 1000, '2026-11-01', 'PAID'),
(2, 102, 1800, '2026-11-05', 'PAID'),
(3, 103, 3000, '2026-11-05', 'PAID'),
(4, 104, 500, '2026-12-01', 'PAID'),
(5, 105, 1600, '2026-12-02', 'PAID'),
(6, 106, 3000, '2026-12-02', 'PAID'),
(7, 107, 2000, '2026-12-10', 'PAID');


-- 12. DISPLAY ALL TABLES

SELECT * FROM customers;
SELECT * FROM products;
SELECT * FROM orders;
SELECT * FROM order_items;
SELECT * FROM payments;


-- =========================================
-- TASK 1: EIGHT REPORT QUERIES
-- =========================================


-- QUERY 1: TOP 5 PRODUCTS BY REVENUE

SELECT
    p.product_name,
    SUM(oi.quantity * oi.unit_price) AS total_revenue
FROM products p
JOIN order_items oi
ON p.product_id = oi.product_id
GROUP BY p.product_id, p.product_name
ORDER BY total_revenue DESC
LIMIT 5;


-- QUERY 2: MONTH-WISE SALES

SELECT
    DATE_FORMAT(o.order_date, '%Y-%m') AS sales_month,
    COUNT(DISTINCT o.order_id) AS total_orders,
    SUM(oi.quantity * oi.unit_price) AS monthly_sales
FROM orders o
JOIN order_items oi
ON o.order_id = oi.order_id
GROUP BY DATE_FORMAT(o.order_date, '%Y-%m')
ORDER BY sales_month;


-- QUERY 3: CUSTOMERS WITH MORE THAN THREE ORDERS

SELECT
    c.customer_name,
    COUNT(o.order_id) AS total_orders
FROM customers c
JOIN orders o
ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.customer_name
HAVING COUNT(o.order_id) > 3;


-- QUERY 4: AVERAGE BASKET VALUE PER CITY

SELECT
    c.city,
    ROUND(AVG(ot.basket_value), 2) AS average_basket_value
FROM customers c
JOIN orders o
ON c.customer_id = o.customer_id
JOIN (
    SELECT
        order_id,
        SUM(quantity * unit_price) AS basket_value
    FROM order_items
    GROUP BY order_id
) ot
ON o.order_id = ot.order_id
GROUP BY c.city;


-- QUERY 5: ORDERS WITHOUT PAYMENT

SELECT
    o.order_id,
    o.order_date,
    c.customer_name
FROM orders o
JOIN customers c
ON o.customer_id = c.customer_id
LEFT JOIN payments p
ON o.order_id = p.order_id
WHERE p.payment_id IS NULL;


-- QUERY 6: CUSTOMERS WITH NO ORDERS

SELECT
    c.customer_id,
    c.customer_name,
    c.city
FROM customers c
LEFT JOIN orders o
ON c.customer_id = o.customer_id
WHERE o.order_id IS NULL;


-- QUERY 7: PRODUCT CATEGORY REVENUE SHARE

SELECT
    p.category,
    SUM(oi.quantity * oi.unit_price) AS category_revenue,
    ROUND(
        SUM(oi.quantity * oi.unit_price) * 100 /
        (SELECT SUM(quantity * unit_price)
         FROM order_items), 2
    ) AS revenue_percentage
FROM products p
JOIN order_items oi
ON p.product_id = oi.product_id
GROUP BY p.category
ORDER BY category_revenue DESC;


-- QUERY 8: DAY WITH HIGHEST SALES

SELECT
    o.order_date,
    SUM(oi.quantity * oi.unit_price) AS daily_sales
FROM orders o
JOIN order_items oi
ON o.order_id = oi.order_id
GROUP BY o.order_date
ORDER BY daily_sales DESC
LIMIT 1;


-- =========================================
-- TASK 2: STRING, DATE AND MATH FUNCTIONS
-- =========================================

SELECT
    UPPER(c.customer_name) AS customer_name,
    CONCAT('Customer from ', c.city) AS customer_location,
    DATE_FORMAT(o.order_date, '%d-%M-%Y') AS formatted_order_date,
    DATEDIFF('2026-12-24', o.order_date) AS days_since_order,
    ROUND(oi.quantity * oi.unit_price, 2) AS order_amount
FROM customers c
JOIN orders o
ON c.customer_id = o.customer_id
JOIN order_items oi
ON o.order_id = oi.order_id
WHERE o.order_id = 101;


-- =========================================
-- TASK 3: NULL BEHAVIOUR
-- =========================================

SELECT
    COUNT(*) AS total_orders,
    COUNT(p.payment_amount) AS paid_orders,
    SUM(p.payment_amount) AS total_payment,
    AVG(p.payment_amount) AS average_payment
FROM orders o
LEFT JOIN payments p
ON o.order_id = p.order_id;


-- =========================================
-- TASK 4: WHERE AND HAVING
-- =========================================


-- WHERE EXAMPLE

SELECT *
FROM orders
WHERE order_date BETWEEN '2026-12-01' AND '2026-12-31';


-- HAVING EXAMPLE

SELECT
    customer_id,
    COUNT(order_id) AS total_orders
FROM orders
GROUP BY customer_id
HAVING COUNT(order_id) > 3;


