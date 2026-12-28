
USE retail_inventory_reservation;

-- TASK 3: Rank products by sales within each category
-- Return the top three products from each category.

WITH product_sales AS (
    SELECT
        p.product_id,
        p.product_name,
        c.category_name,
        SUM(oi.quantity * oi.unit_price) AS total_sales
    FROM products p
    JOIN categories c
    ON p.category_id = c.category_id
    JOIN order_items oi
    ON p.product_id = oi.product_id
    JOIN orders o
    ON oi.order_id = o.order_id
    WHERE o.order_status = 'PAID'
    GROUP BY
        p.product_id,
        p.product_name,
        c.category_name
),
ranked_products AS (
    SELECT
        product_id,
        product_name,
        category_name,
        total_sales,
        ROW_NUMBER() OVER (
            PARTITION BY category_name
            ORDER BY total_sales DESC, product_id
        ) AS row_num
    FROM product_sales
)
SELECT *
FROM ranked_products
WHERE row_num <= 3
ORDER BY category_name, row_num;

/*
OUTPUT

+------------+--------------+---------------+-------------+---------+
| product_id | product_name | category_name | total_sales | row_num |
+------------+--------------+---------------+-------------+---------+
|          1 | Mouse        | Accessories   |     5000.00 |       1 |
|          2 | Keyboard     | Accessories   |     5000.00 |       2 |
|          3 | USB Hub      | Accessories   |     4900.00 |       3 |
|          6 | Laptop       | Electronics   |   100000.00 |       1 |
|          4 | Monitor      | Electronics   |    24000.00 |       2 |
|          5 | Webcam       | Electronics   |    17500.00 |       3 |
+------------+--------------+---------------+-------------+---------+
6 rows in set
*/

-- TASK 4: Month-on-month product sales using LAG and LEAD

WITH monthly_sales AS (
    SELECT
        p.product_id,
        p.product_name,
        DATE_FORMAT(o.order_date, '%Y-%m') AS sales_month,
        SUM(oi.quantity * oi.unit_price) AS monthly_sales
    FROM products p
    JOIN order_items oi
    ON p.product_id = oi.product_id
    JOIN orders o
    ON oi.order_id = o.order_id
    WHERE o.order_status = 'PAID'
    GROUP BY
        p.product_id,
        p.product_name,
        DATE_FORMAT(o.order_date, '%Y-%m')
),
sales_changes AS (
    SELECT
        product_id,
        product_name,
        sales_month,
        monthly_sales,
        LAG(monthly_sales) OVER (
            PARTITION BY product_id
            ORDER BY sales_month
        ) AS previous_month_sales,
        LEAD(monthly_sales) OVER (
            PARTITION BY product_id
            ORDER BY sales_month
        ) AS next_month_sales
    FROM monthly_sales
)
SELECT
    product_name,
    sales_month,
    monthly_sales,
    previous_month_sales,
    monthly_sales - previous_month_sales AS sales_change,
    next_month_sales
FROM sales_changes
ORDER BY product_id, sales_month;

/*
OUTPUT

+--------------+-------------+--------------+----------------------+-------------+------------------+
| product_name | sales_month | monthly_sales| previous_month_sales| sales_change| next_month_sales |
+--------------+-------------+--------------+----------------------+-------------+------------------+
| Mouse        | 2026-11     |      2000.00 |                 NULL |        NULL |          3000.00 |
| Mouse        | 2026-12     |      3000.00 |              2000.00 |     1000.00 |             NULL |
| Keyboard     | 2026-11     |      2000.00 |                 NULL |        NULL |          3000.00 |
| Keyboard     | 2026-12     |      3000.00 |              2000.00 |     1000.00 |             NULL |
| USB Hub      | 2026-11     |      3500.00 |                 NULL |        NULL |          1400.00 |
| USB Hub      | 2026-12     |      1400.00 |              3500.00 |    -2100.00 |             NULL |
| Monitor      | 2026-11     |      8000.00 |                 NULL |        NULL |         16000.00 |
| Monitor      | 2026-12     |     16000.00 |              8000.00 |     8000.00 |             NULL |
| Webcam       | 2026-11     |      7500.00 |                 NULL |       NULL  |         10000.00 |
| Webcam       | 2026-12     |     10000.00 |              7500.00 |     2500.00 |             NULL |
| Laptop       | 2026-11     |     50000.00 |                 NULL |        NULL |         50000.00 |
| Laptop       | 2026-12     |     50000.00 |             50000.00 |        0.00 |             NULL |
+--------------+-------------+--------------+----------------------+-------------+------------------+
12 rows in set
*/
