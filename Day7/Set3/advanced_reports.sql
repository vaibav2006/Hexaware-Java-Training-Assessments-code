DROP DATABASE IF EXISTS retail_returns;
CREATE DATABASE retail_returns;
USE retail_returns;

-- 1. STORES TABLE

CREATE TABLE stores (
    store_id INT PRIMARY KEY,
    store_name VARCHAR(100) NOT NULL,
    city VARCHAR(50),
    region VARCHAR(50)
);


-- 2. CUSTOMERS TABLE

CREATE TABLE customers (
    customer_id INT PRIMARY KEY,
    customer_name VARCHAR(100) NOT NULL,
    city VARCHAR(50)
);


-- 3. PRODUCTS TABLE

CREATE TABLE products (
    product_id INT PRIMARY KEY,
    product_name VARCHAR(100) NOT NULL,
    category VARCHAR(50),
    price DECIMAL(10,2)
);


-- 4. EMPLOYEES TABLE

CREATE TABLE employees (
    employee_id INT PRIMARY KEY,
    employee_name VARCHAR(100) NOT NULL,
    store_id INT,
    manager_id INT,
    FOREIGN KEY (store_id) REFERENCES stores(store_id),
    FOREIGN KEY (manager_id) REFERENCES employees(employee_id)
);


-- 5. SALES TABLE

CREATE TABLE sales (
    sale_id INT PRIMARY KEY,
    customer_id INT NOT NULL,
    store_id INT NOT NULL,
    sale_date DATE NOT NULL,
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    FOREIGN KEY (store_id) REFERENCES stores(store_id)
);


-- 6. SALE ITEMS TABLE

CREATE TABLE sale_items (
    sale_item_id INT PRIMARY KEY,
    sale_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity INT NOT NULL,
    unit_price DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (sale_id) REFERENCES sales(sale_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);


-- 7. RETURNS TABLE

CREATE TABLE returns (
    return_id INT PRIMARY KEY,
    sale_item_id INT NOT NULL,
    customer_id INT NULL,
    store_id INT NOT NULL,
    return_date DATE NOT NULL,
    return_quantity INT NOT NULL,
    return_reason VARCHAR(100),
    FOREIGN KEY (sale_item_id) REFERENCES sale_items(sale_item_id),
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    FOREIGN KEY (store_id) REFERENCES stores(store_id)
);


-- 8. REFUNDS TABLE

CREATE TABLE refunds (
    refund_id INT PRIMARY KEY,
    return_id INT NOT NULL,
    refund_amount DECIMAL(10,2) NOT NULL,
    refund_date DATE,
    refund_status VARCHAR(20),
    FOREIGN KEY (return_id) REFERENCES returns(return_id)
);

-- STORES

INSERT INTO stores VALUES
(1, 'Chennai Central Store', 'Chennai', 'South'),
(2, 'Madurai Store', 'Madurai', 'South'),
(3, 'Trichy Store', 'Trichy', 'South'),
(4, 'Coimbatore Store', 'Coimbatore', 'West'),
(5, 'Salem Store', 'Salem', 'West');


-- CUSTOMERS

INSERT INTO customers VALUES
(1, 'Arun', 'Chennai'),
(2, 'Priya', 'Madurai'),
(3, 'Kavin', 'Salem'),
(4, 'Divya', 'Trichy'),
(5, 'Rahul', 'Coimbatore'),
(6, 'Meena', 'Chennai');


-- PRODUCTS

INSERT INTO products VALUES
(101, 'Laptop', 'Electronics', 50000.00),
(102, 'Mobile', 'Electronics', 20000.00),
(103, 'Headphones', 'Accessories', 3000.00),
(104, 'Keyboard', 'Accessories', 2000.00),
(105, 'Chair', 'Furniture', 5000.00);


-- EMPLOYEES

INSERT INTO employees VALUES
(1, 'Ravi', 1, NULL),
(2, 'Meena', 1, 1),
(3, 'Kumar', 2, 1),
(4, 'Anitha', 3, 2),
(5, 'Suresh', 4, NULL),
(6, 'Priya', 5, 5);


-- SALES

INSERT INTO sales VALUES
(201, 1, 1, '2026-11-01'),
(202, 2, 1, '2026-11-05'),
(203, 3, 2, '2026-11-10'),
(204, 4, 2, '2026-11-15'),
(205, 5, 3, '2026-11-20'),
(206, 1, 3, '2026-12-01'),
(207, 6, 4, '2026-12-05'),
(208, 2, 5, '2026-12-10'),
(209, 3, 4, '2026-12-12'),
(210, 4, 1, '2026-12-15');


-- SALE ITEMS

INSERT INTO sale_items VALUES
(1, 201, 101, 10, 50000.00),
(2, 201, 102, 20, 20000.00),
(3, 202, 103, 30, 3000.00),
(4, 202, 104, 20, 2000.00),
(5, 203, 101, 10, 50000.00),
(6, 203, 102, 10, 20000.00),
(7, 204, 103, 20, 3000.00),
(8, 204, 104, 10, 2000.00),
(9, 205, 105, 20, 5000.00),
(10, 206, 101, 5, 50000.00),
(11, 206, 102, 10, 20000.00),
(12, 207, 103, 20, 3000.00),
(13, 207, 105, 10, 5000.00),
(14, 208, 104, 30, 2000.00),
(15, 209, 101, 5, 50000.00),
(16, 210, 102, 10, 20000.00);


-- RETURNS

INSERT INTO returns VALUES
(301, 1, 1, 1, '2026-11-10', 2, 'Damaged product'),
(302, 2, 1, 1, '2026-11-12', 3, 'Wrong item'),
(303, 3, 2, 1, '2026-11-15', 5, 'Defective'),
(304, 5, 3, 2, '2026-11-20', 2, 'Damaged product'),
(305, 7, 4, 2, '2026-11-25', 3, 'Wrong item'),
(306, 9, 5, 3, '2026-11-28', 4, 'Quality issue'),
(307, 10, 1, 3, '2026-12-05', 1, 'Defective'),
(308, 12, 6, 4, '2026-12-10', 4, 'Damaged product'),
(309, 14, 2, 5, '2026-12-15', 5, 'Wrong item'),
(310, 15, NULL, 4, '2026-12-18', 1, 'Unknown customer');


-- REFUNDS

INSERT INTO refunds VALUES
(401, 301, 100000.00, '2026-11-12', 'COMPLETED'),
(402, 302, 60000.00, '2026-11-14', 'COMPLETED'),
(403, 303, 15000.00, '2026-11-18', 'COMPLETED'),
(404, 304, 100000.00, '2026-11-22', 'COMPLETED'),
(405, 305, 9000.00, NULL, 'PENDING'),
(406, 306, 20000.00, '2026-12-01', 'COMPLETED'),
(407, 307, 50000.00, '2026-12-08', 'COMPLETED'),
(408, 308, 12000.00, NULL, 'PENDING'),
(409, 309, 10000.00, '2026-12-18', 'COMPLETED');


-- REPORT DATE

SET @report_date = '2026-12-24';


-- =====================================================
-- TASK 1: TEN BUSINESS QUESTIONS USING JOINS
-- =====================================================


-- QUERY 1: PRODUCTS WITH RETURN RATE ABOVE 10 PERCENT

SELECT
    p.product_id,
    p.product_name,
    SUM(si.quantity) AS total_sold,
    COALESCE(SUM(r.return_quantity), 0) AS total_returned,
    ROUND(
        COALESCE(SUM(r.return_quantity), 0) * 100.0 /
        SUM(si.quantity), 2
    ) AS return_rate
FROM products p
INNER JOIN sale_items si
    ON p.product_id = si.product_id
LEFT JOIN returns r
    ON si.sale_item_id = r.sale_item_id
GROUP BY p.product_id, p.product_name
HAVING return_rate > 10;


-- QUERY 2: CUSTOMERS WITH RETURNS BUT NO REFUND RECORD

SELECT DISTINCT
    c.customer_id,
    c.customer_name
FROM customers c
INNER JOIN returns r
    ON c.customer_id = r.customer_id
LEFT JOIN refunds rf
    ON r.return_id = rf.return_id
WHERE rf.refund_id IS NULL;


-- QUERY 3: STORES WITH THE HIGHEST REFUND VALUE IN EACH REGION

SELECT
    st.region,
    st.store_name,
    SUM(rf.refund_amount) AS total_refund
FROM stores st
INNER JOIN refunds rf
    ON st.store_id = (
        SELECT r.store_id
        FROM returns r
        WHERE r.return_id = rf.return_id
    )
GROUP BY st.store_id, st.store_name, st.region
HAVING SUM(rf.refund_amount) = (
    SELECT MAX(store_refund)
    FROM (
        SELECT
            st2.store_id,
            SUM(rf2.refund_amount) AS store_refund
        FROM stores st2
        INNER JOIN returns r2
            ON st2.store_id = r2.store_id
        INNER JOIN refunds rf2
            ON r2.return_id = rf2.return_id
        WHERE st2.region = st.region
        GROUP BY st2.store_id
    ) AS region_totals
);


-- QUERY 4: EMPLOYEES AND THEIR MANAGERS

SELECT
    e.employee_name AS employee,
    m.employee_name AS manager,
    s.store_name
FROM employees e
LEFT JOIN employees m
    ON e.manager_id = m.employee_id
LEFT JOIN stores s
    ON e.store_id = s.store_id;


-- QUERY 5: RETURN DETAILS WITH PRODUCT AND CUSTOMER

SELECT
    r.return_id,
    p.product_name,
    c.customer_name,
    st.store_name,
    r.return_quantity,
    r.return_date,
    r.return_reason
FROM returns r
INNER JOIN sale_items si
    ON r.sale_item_id = si.sale_item_id
INNER JOIN products p
    ON si.product_id = p.product_id
LEFT JOIN customers c
    ON r.customer_id = c.customer_id
INNER JOIN stores st
    ON r.store_id = st.store_id;


-- QUERY 6: PRODUCT-WISE TOTAL RETURN QUANTITY

SELECT
    p.product_name,
    COALESCE(SUM(r.return_quantity), 0) AS total_return_quantity
FROM products p
LEFT JOIN sale_items si
    ON p.product_id = si.product_id
LEFT JOIN returns r
    ON si.sale_item_id = r.sale_item_id
GROUP BY p.product_id, p.product_name;


-- QUERY 7: STORE-WISE REFUND SUMMARY

SELECT
    st.store_name,
    COUNT(rf.refund_id) AS total_refunds,
    COALESCE(SUM(rf.refund_amount), 0) AS total_refund_value
FROM stores st
LEFT JOIN returns r
    ON st.store_id = r.store_id
LEFT JOIN refunds rf
    ON r.return_id = rf.return_id
GROUP BY st.store_id, st.store_name;


-- QUERY 8: PENDING REFUNDS

SELECT
    rf.refund_id,
    r.return_id,
    st.store_name,
    rf.refund_amount,
    rf.refund_status
FROM refunds rf
INNER JOIN returns r
    ON rf.return_id = r.return_id
INNER JOIN stores st
    ON r.store_id = st.store_id
WHERE rf.refund_status = 'PENDING';


-- QUERY 9: CUSTOMER-WISE TOTAL REFUND VALUE

SELECT
    c.customer_id,
    c.customer_name,
    COALESCE(SUM(rf.refund_amount), 0) AS total_refund
FROM customers c
LEFT JOIN returns r
    ON c.customer_id = r.customer_id
LEFT JOIN refunds rf
    ON r.return_id = rf.return_id
GROUP BY c.customer_id, c.customer_name;


-- QUERY 10: MONTH-WISE RETURN AND REFUND SUMMARY

SELECT
    DATE_FORMAT(r.return_date, '%Y-%m') AS return_month,
    COUNT(DISTINCT r.return_id) AS total_returns,
    COUNT(rf.refund_id) AS total_refunds,
    COALESCE(SUM(rf.refund_amount), 0) AS total_refund_value
FROM returns r
LEFT JOIN refunds rf
    ON r.return_id = rf.return_id
GROUP BY DATE_FORMAT(r.return_date, '%Y-%m')
ORDER BY return_month;


-- =====================================================
-- TASK 2: NULL PITFALL WITH NOT IN AND NOT EXISTS
-- =====================================================

-- QUERY 11: NOT IN VERSION

SELECT
    customer_id,
    customer_name
FROM customers
WHERE customer_id NOT IN (
    SELECT customer_id
    FROM returns
);


-- QUERY 12: CORRECTED VERSION USING NOT EXISTS

SELECT
    c.customer_id,
    c.customer_name
FROM customers c
WHERE NOT EXISTS (
    SELECT 1
    FROM returns r
    WHERE r.customer_id = c.customer_id
);


-- =====================================================
-- TASK 3: ANY AND ALL OPERATORS
-- =====================================================


SELECT
    st.store_id,
    st.store_name,
    st.region,
    COALESCE(SUM(rf.refund_amount), 0) AS total_refund
FROM stores st
LEFT JOIN returns r
    ON st.store_id = r.store_id
LEFT JOIN refunds rf
    ON r.return_id = rf.return_id
GROUP BY st.store_id, st.store_name, st.region
HAVING COALESCE(SUM(rf.refund_amount), 0) > ANY (
    SELECT other_store.total_refund
    FROM (
        SELECT
            st2.store_id,
            st2.region,
            COALESCE(SUM(rf2.refund_amount), 0) AS total_refund
        FROM stores st2
        LEFT JOIN returns r2
            ON st2.store_id = r2.store_id
        LEFT JOIN refunds rf2
            ON r2.return_id = rf2.return_id
        GROUP BY st2.store_id, st2.region
    ) AS other_store
    WHERE other_store.region = st.region
    AND other_store.store_id <> st.store_id
);


-- QUERY 14: STORES WITH REFUNDS GREATER THAN ALL

SELECT
    st.store_id,
    st.store_name,
    st.region,
    COALESCE(SUM(rf.refund_amount), 0) AS total_refund
FROM stores st
LEFT JOIN returns r
    ON st.store_id = r.store_id
LEFT JOIN refunds rf
    ON r.return_id = rf.return_id
GROUP BY st.store_id, st.store_name, st.region
HAVING COALESCE(SUM(rf.refund_amount), 0) > ALL (
    SELECT other_store.total_refund
    FROM (
        SELECT
            st2.store_id,
            st2.region,
            COALESCE(SUM(rf2.refund_amount), 0) AS total_refund
        FROM stores st2
        LEFT JOIN returns r2
            ON st2.store_id = r2.store_id
        LEFT JOIN refunds rf2
            ON r2.return_id = rf2.return_id
        GROUP BY st2.store_id, st2.region
    ) AS other_store
    WHERE other_store.region = st.region
    AND other_store.store_id <> st.store_id
);


-- =====================================================
-- TASK 4: TWO NESTED SUBQUERIES
-- =====================================================

-- QUERY 15: PRODUCTS WHOSE RETURN QUANTITY IS GREATER

SELECT
    p.product_id,
    p.product_name,
    (
        SELECT COALESCE(SUM(r.return_quantity), 0)
        FROM sale_items si
        INNER JOIN returns r
            ON si.sale_item_id = r.sale_item_id
        WHERE si.product_id = p.product_id
    ) AS total_return_quantity
FROM products p
WHERE (
    SELECT COALESCE(SUM(r.return_quantity), 0)
    FROM sale_items si
    INNER JOIN returns r
        ON si.sale_item_id = r.sale_item_id
    WHERE si.product_id = p.product_id
) > (
    SELECT AVG(product_returns)
    FROM (
        SELECT
            COALESCE(SUM(r2.return_quantity), 0) AS product_returns
        FROM products p2
        LEFT JOIN sale_items si2
            ON p2.product_id = si2.product_id
        LEFT JOIN returns r2
            ON si2.sale_item_id = r2.sale_item_id
        GROUP BY p2.product_id
    ) AS return_summary
);


-- QUERY 16: STORES WHOSE REFUND VALUE IS GREATER


SELECT
    st.store_id,
    st.store_name,
    (
        SELECT COALESCE(SUM(rf.refund_amount), 0)
        FROM returns r
        INNER JOIN refunds rf
            ON r.return_id = rf.return_id
        WHERE r.store_id = st.store_id
    ) AS total_refund
FROM stores st
WHERE (
    SELECT COALESCE(SUM(rf.refund_amount), 0)
    FROM returns r
    INNER JOIN refunds rf
        ON r.return_id = rf.return_id
    WHERE r.store_id = st.store_id
) > (
    SELECT AVG(store_refund)
    FROM (
        SELECT
            COALESCE(SUM(rf2.refund_amount), 0) AS store_refund
        FROM stores st2
        LEFT JOIN returns r2
            ON st2.store_id = r2.store_id
        LEFT JOIN refunds rf2
            ON r2.return_id = rf2.return_id
        GROUP BY st2.store_id
    ) AS store_summary
);


-- =====================================================
-- TASK 5: EXPLANATION NOTE
-- =====================================================

/*
QUERY 1:
INNER JOIN connects products and sold items.
LEFT JOIN includes returned quantities where available.
The return rate is calculated as returned quantity divided
by sold quantity, multiplied by 100.

QUERY 2:
INNER JOIN finds customers with returns.
LEFT JOIN finds matching refunds.
IS NULL identifies returns without a refund record.

QUERY 3:
JOIN combines stores, returns and refunds.
The nested subquery calculates each store's total refund
within its region. MAX identifies the highest refund value.

QUERY 4:
SELF JOIN connects employees with their managers.
LEFT JOIN ensures employees without managers are displayed.

QUERY 5:
INNER JOIN retrieves product and store information.
LEFT JOIN retains returns even if the customer ID is NULL.

QUERY 6:
LEFT JOIN includes every product, including products
without returns. SUM calculates total returned quantity.

QUERY 7:
LEFT JOIN includes all stores, even stores without refunds.
COUNT and SUM calculate the refund summary.

QUERY 8:
INNER JOIN retrieves pending refunds with their return
and store information.

QUERY 9:
LEFT JOIN includes customers even if they have no returns.
COALESCE replaces NULL refund totals with zero.

QUERY 10:
LEFT JOIN includes returns even when a refund record
does not exist. DATE_FORMAT groups records by month.

QUERY 11:
NOT IN is affected by NULL values returned by its subquery.
If the subquery contains NULL, the comparison can evaluate
to UNKNOWN and return no matching rows.

QUERY 12:
NOT EXISTS checks each customer for a matching return.
It correctly handles NULL values because NULL customer IDs
do not match customer IDs through equality.

QUERY 13:
ANY returns stores whose refund total is greater than
at least one other store's refund total in the same region.

QUERY 14:
ALL returns stores whose refund total is greater than
every other store's refund total in the same region.

QUERY 15:
The nested subquery calculates the return quantity for each
product and compares it with the average return quantity
across all products.

QUERY 16:
The nested subquery calculates each store's total refund
and compares it with the average refund value across
all stores.

SCALABILITY EXPLANATION FOR 100 TIMES MORE DATA:

1. Product return rate:
   Index product_id in sale_items and sale_item_id in returns.
   Aggregate large datasets efficiently and consider summary
   tables for frequently requested return rates.

2. Customers with returns but no refunds:
   Index customer_id in returns and return_id in refunds.
   EXISTS and indexed joins can reduce unnecessary scanning.

3. Highest refund value by region:
   Index store_id in returns and return_id in refunds.
   Pre-aggregate store refund totals before comparing stores.

4. Employees and managers:
   Index manager_id and store_id in employees.
   The self join can retrieve manager relationships efficiently.

5. Return details:
   Index sale_item_id, customer_id and store_id in returns.
   Index product_id in sale_items to improve joins.

6. Product-wise return quantity:
   Index product_id in sale_items and sale_item_id in returns.
   Maintain periodic product return summaries for reporting.

7. Store-wise refund summary:
   Index store_id in returns and return_id in refunds.
   Use pre-aggregated refund summaries for frequent reports.

8. Pending refunds:
   Index refund_status and return_id in refunds.
   This helps filter pending records without scanning
   every refund row.

9. Customer-wise refund value:
   Index customer_id in returns and return_id in refunds.
   Consider summary tables for large customer histories.

10. Monthly return and refund summary:
    Index return_date and return_id.
    Partition large historical return tables by date when
    appropriate, and use monthly summary tables.

GENERAL SCALABILITY NOTES:

- Add indexes to frequently used JOIN and WHERE columns.
- Use EXPLAIN to inspect query execution plans.
- Avoid unnecessary SELECT * in large reporting queries.
- Use pagination when displaying detailed records.
- Use summary tables for repeated aggregate calculations.
- Consider partitioning large historical tables.
- Monitor index size and update overhead.
- Test query performance with realistic large datasets.

*/


-- =====================================================
-- DISPLAY TABLE DATA
-- =====================================================

SELECT * FROM stores;
SELECT * FROM customers;
SELECT * FROM products;
SELECT * FROM employees;
SELECT * FROM sales;
SELECT * FROM sale_items;
SELECT * FROM returns;
SELECT * FROM refunds;


-- =====================================================
-- END OF ADVANCED_REPORTS.SQL
-- =====================================================
