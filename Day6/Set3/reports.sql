DROP DATABASE IF EXISTS telecom_management;
CREATE DATABASE telecom_management;
USE telecom_management;


-- CREATE CIRCLES TABLE

CREATE TABLE circles (
    circle_id INT PRIMARY KEY,
    circle_name VARCHAR(50) NOT NULL
);


-- CREATE PLANS TABLE

CREATE TABLE plans (
    plan_id INT PRIMARY KEY,
    plan_name VARCHAR(50) NOT NULL,
    monthly_charge DECIMAL(10,2),
    data_limit_gb DECIMAL(10,2)
);


-- CREATE SUBSCRIBERS TABLE

CREATE TABLE subscribers (
    subscriber_id INT PRIMARY KEY,
    subscriber_name VARCHAR(100) NOT NULL,
    phone_number VARCHAR(15) UNIQUE,
    circle_id INT,
    plan_id INT,
    FOREIGN KEY (circle_id) REFERENCES circles(circle_id),
    FOREIGN KEY (plan_id) REFERENCES plans(plan_id)
);


-- CREATE CALL RECORDS TABLE

CREATE TABLE call_records (
    record_id INT PRIMARY KEY,
    subscriber_id INT,
    usage_date DATE,
    call_minutes DECIMAL(8,2),
    data_used_gb DECIMAL(8,2),
    FOREIGN KEY (subscriber_id) REFERENCES subscribers(subscriber_id)
);


-- CREATE INVOICES TABLE

CREATE TABLE invoices (
    invoice_id INT PRIMARY KEY,
    subscriber_id INT,
    invoice_date DATE,
    due_date DATE,
    amount DECIMAL(10,2),
    payment_status VARCHAR(20) DEFAULT 'UNPAID',
    FOREIGN KEY (subscriber_id) REFERENCES subscribers(subscriber_id)
);


-- INSERT CIRCLE DETAILS

INSERT INTO circles VALUES
(1, 'Chennai'),
(2, 'Madurai'),
(3, 'Trichy');


-- INSERT PLAN DETAILS

INSERT INTO plans VALUES
(1, 'Basic', 299.00, 2.00),
(2, 'Standard', 499.00, 5.00),
(3, 'Premium', 799.00, 10.00),
(4, 'Unlimited', 999.00, 20.00);


-- INSERT SUBSCRIBER DETAILS

INSERT INTO subscribers VALUES
(1, 'Arun', '9876500001', 1, 1),
(2, 'Priya', '9876500002', 1, 2),
(3, 'Kavin', '9876500003', 2, 1),
(4, 'Divya', '9876500004', 2, 3),
(5, 'Rahul', '9876500005', 3, 2),
(6, 'Meena', '9876500006', 1, 4);


-- INSERT CALL RECORDS

INSERT INTO call_records VALUES
(1, 1, '2026-11-05', 120, 1.50),
(2, 1, '2026-11-15', 90, 1.00),
(3, 1, '2026-12-05', 60, 1.00),
(4, 2, '2026-12-06', 200, 3.00),
(5, 4, '2026-12-08', 300, 8.00),
(6, 5, '2026-12-10', 150, 6.00),
(7, 6, '2026-12-12', 400, 15.00);


-- INSERT INVOICE DETAILS

INSERT INTO invoices VALUES
(1, 1, '2026-11-01', '2026-11-15', 299.00, 'UNPAID'),
(2, 2, '2026-11-01', '2026-11-15', 499.00, 'PAID'),
(3, 3, '2026-11-01', '2026-11-15', 299.00, 'PAID'),
(4, 1, '2026-12-01', '2026-12-15', 299.00, 'UNPAID'),
(5, 2, '2026-12-01', '2026-12-15', 499.00, 'PAID'),
(6, 4, '2026-12-01', '2026-12-20', 799.00, 'UNPAID'),
(7, 5, '2026-12-01', '2026-12-05', 499.00, 'UNPAID'),
(8, 6, '2026-12-01', '2026-12-20', 999.00, 'PAID'),
(9, 4, '2026-11-01', '2026-11-15', 799.00, 'PAID');


SET @report_date = '2026-12-24';


-- TASK 1: WRITE EIGHT REPORT QUERIES


SELECT
    p.plan_name,
    IFNULL(SUM(cr.call_minutes), 0) AS total_call_minutes
FROM plans p
LEFT JOIN subscribers s
    ON p.plan_id = s.plan_id
LEFT JOIN call_records cr
    ON s.subscriber_id = cr.subscriber_id
GROUP BY p.plan_id, p.plan_name
ORDER BY p.plan_id;


-- QUERY 2: SUBSCRIBERS EXCEEDING THEIR DATA LIMIT
-- Purpose: Identify subscribers whose monthly data usage exceeds their plan limit.
-- Expected: Arun 2.50 GB and Rahul 6.00 GB.

SELECT
    s.subscriber_name,
    p.plan_name,
    DATE_FORMAT(cr.usage_date, '%Y-%m') AS usage_month,
    p.data_limit_gb,
    SUM(cr.data_used_gb) AS total_data_used
FROM subscribers s
INNER JOIN plans p
    ON s.plan_id = p.plan_id
INNER JOIN call_records cr
    ON s.subscriber_id = cr.subscriber_id
GROUP BY
    s.subscriber_id,
    s.subscriber_name,
    p.plan_name,
    p.data_limit_gb,
    DATE_FORMAT(cr.usage_date, '%Y-%m')
HAVING SUM(cr.data_used_gb) > p.data_limit_gb;


-- QUERY 3: MONTH-WISE REVENUE
-- Purpose: Calculate total invoice revenue for each month.
-- Expected: November 1597 and December 3095.

SELECT
    DATE_FORMAT(invoice_date, '%Y-%m') AS invoice_month,
    SUM(amount) AS total_revenue
FROM invoices
GROUP BY DATE_FORMAT(invoice_date, '%Y-%m')
ORDER BY invoice_month;


-- QUERY 4: INVOICES OVERDUE BY MORE THAN 15 DAYS
-- Purpose: Find unpaid invoices whose due dates are more than 15 days past.
-- Expected: Arun invoice 1 and Rahul invoice 7.

SELECT
    CONCAT(
        'TEL-',
        DATE_FORMAT(i.invoice_date, '%Y%m'),
        '-',
        LPAD(i.invoice_id, 4, '0')
    ) AS formatted_invoice_number,
    s.subscriber_name,
    i.amount,
    i.due_date,
    DATEDIFF(@report_date, i.due_date) AS overdue_days,
    CASE
        WHEN i.payment_status = 'PAID' THEN 'PAID'
        WHEN i.due_date < DATE_SUB(@report_date, INTERVAL 15 DAY)
            THEN 'OVERDUE MORE THAN 15 DAYS'
        ELSE 'NOT YET OVERDUE BY 15 DAYS'
    END AS due_date_status
FROM invoices i
INNER JOIN subscribers s
    ON i.subscriber_id = s.subscriber_id
WHERE i.payment_status = 'UNPAID'
AND DATEDIFF(@report_date, i.due_date) > 15;


-- QUERY 5: SUBSCRIBERS WITH NO USAGE
-- Purpose: Find subscribers who do not have any call or data usage records.
-- Expected: Kavin.

SELECT
    s.subscriber_id,
    s.subscriber_name,
    s.phone_number
FROM subscribers s
LEFT JOIN call_records cr
    ON s.subscriber_id = cr.subscriber_id
WHERE cr.record_id IS NULL;


-- QUERY 6: ARPU BY CIRCLE
-- Purpose: Calculate Average Revenue Per User for each circle.
-- Expected: Chennai 865, Madurai 948.50, Trichy 499.

SELECT
    c.circle_name,
    ROUND(
        SUM(IFNULL(i.amount, 0)) /
        COUNT(DISTINCT s.subscriber_id),
        2
    ) AS arpu
FROM circles c
INNER JOIN subscribers s
    ON c.circle_id = s.circle_id
LEFT JOIN invoices i
    ON s.subscriber_id = i.subscriber_id
GROUP BY c.circle_id, c.circle_name;


-- QUERY 7: PLAN POPULARITY
-- Purpose: Count subscribers using each mobile plan.
-- Expected: Basic 2, Standard 2, Premium 1, Unlimited 1.

SELECT
    p.plan_name,
    COUNT(s.subscriber_id) AS subscriber_count
FROM plans p
LEFT JOIN subscribers s
    ON p.plan_id = s.plan_id
GROUP BY p.plan_id, p.plan_name
ORDER BY subscriber_count DESC;


-- QUERY 8: TOP 10 DATA CONSUMERS
-- Purpose: Display the ten subscribers with the highest data usage.
-- Expected: Meena 15 GB, Divya 8 GB, Rahul 6 GB,
-- Arun 3.5 GB, Priya 3 GB and Kavin 0 GB.

SELECT
    s.subscriber_id,
    s.subscriber_name,
    IFNULL(SUM(cr.data_used_gb), 0) AS total_data_used_gb
FROM subscribers s
LEFT JOIN call_records cr
    ON s.subscriber_id = cr.subscriber_id
GROUP BY s.subscriber_id, s.subscriber_name
ORDER BY total_data_used_gb DESC
LIMIT 10;


-- TASK 2: STRING AND DATE FUNCTIONS


SELECT
    CONCAT(
        'TEL-',
        DATE_FORMAT(i.invoice_date, '%Y%m'),
        '-',
        LPAD(i.invoice_id, 4, '0')
    ) AS invoice_number,
    s.subscriber_name,
    UPPER(i.payment_status) AS payment_status,
    DATE_FORMAT(i.invoice_date, '%d-%b-%Y') AS formatted_invoice_date,
    DATE_FORMAT(i.due_date, '%d-%b-%Y') AS formatted_due_date,
    DATEDIFF(@report_date, i.due_date) AS days_difference,
    CASE
        WHEN i.payment_status = 'PAID' THEN 'PAID'
        WHEN i.due_date < @report_date THEN 'OVERDUE'
        ELSE 'NOT DUE'
    END AS due_status
FROM invoices i
INNER JOIN subscribers s
    ON i.subscriber_id = s.subscriber_id
ORDER BY i.invoice_id;


-- TASK 3: DEMONSTRATE THE EFFECT OF NULL ON SUM AND AVG



SELECT
    s.subscriber_name,
    SUM(cr.data_used_gb) AS sum_without_ifnull,
    AVG(cr.data_used_gb) AS avg_without_ifnull,
    IFNULL(SUM(cr.data_used_gb), 0) AS sum_with_ifnull,
    COALESCE(AVG(cr.data_used_gb), 0) AS avg_with_coalesce
FROM subscribers s
LEFT JOIN call_records cr
    ON s.subscriber_id = cr.subscriber_id
GROUP BY s.subscriber_id, s.subscriber_name;


-- TASK 4: REVENUE PER PLAN AND CIRCLE



SELECT
    p.plan_name,
    c.circle_name,
    SUM(i.amount) AS total_revenue
FROM subscribers s
INNER JOIN plans p
    ON s.plan_id = p.plan_id
INNER JOIN circles c
    ON s.circle_id = c.circle_id
INNER JOIN invoices i
    ON s.subscriber_id = i.subscriber_id
GROUP BY p.plan_name, c.circle_name
ORDER BY p.plan_name, c.circle_name;


-- TASK 5: DOCUMENT QUERY PURPOSE AND EXPECTED OUTPUT

-- Query 1:
-- Displays total call minutes for every plan.
-- Expected: Basic 210, Standard 350, Premium 300, Unlimited 400.

-- Query 2:
-- Displays subscribers who exceed their monthly data limit.
-- Expected: Arun and Rahul.

-- Query 3:
-- Displays total invoice revenue month-wise.
-- Expected: November 1597 and December 3095.

-- Query 4:
-- Displays unpaid invoices overdue by more than 15 days.
-- Expected: Arun's invoice and Rahul's invoice.

-- Query 5:
-- Displays subscribers who have no usage records.
-- Expected: Kavin.

-- Query 6:
-- Displays Average Revenue Per User for each circle.
-- Expected: Chennai 865, Madurai 948.50, Trichy 499.

-- Query 7:
-- Displays the popularity of each mobile plan.
-- Expected: Basic 2, Standard 2, Premium 1, Unlimited 1.

-- Query 8:
-- Displays the top 10 subscribers based on data consumption.
-- Expected: Six subscribers are displayed in descending usage order.

-- Additional Task 2:
-- Displays formatted invoice numbers and due-date status.

-- Additional Task 3:
-- Demonstrates NULL handling using SUM, AVG, IFNULL and COALESCE.

-- Additional Task 4:
-- Displays total revenue grouped by plan and circle.


