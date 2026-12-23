

-- 1. CREATE DATABASE
DROP DATABASE IF EXISTS insurance_management;
CREATE DATABASE insurance_management;
USE insurance_management;

-- 2. CREATE TABLES

CREATE TABLE customers (
    customer_id INT PRIMARY KEY,
    customer_name VARCHAR(100) NOT NULL,
    date_of_birth DATE NOT NULL,
    city VARCHAR(50)
);

CREATE TABLE products (
    product_id INT PRIMARY KEY,
    product_name VARCHAR(100) NOT NULL,
    description VARCHAR(200)
);

CREATE TABLE agents (
    agent_id INT PRIMARY KEY,
    agent_name VARCHAR(100) NOT NULL,
    city VARCHAR(50)
);

CREATE TABLE policies (
    policy_id INT PRIMARY KEY,
    policy_number VARCHAR(30) UNIQUE NOT NULL,
    customer_id INT,
    product_id INT,
    agent_id INT,
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    policy_status VARCHAR(20)
        CHECK (policy_status IN ('ACTIVE', 'EXPIRED', 'CANCELLED')),
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id),
    FOREIGN KEY (agent_id) REFERENCES agents(agent_id)
);

CREATE TABLE premiums (
    premium_id INT PRIMARY KEY,
    policy_id INT,
    premium_amount DECIMAL(12,2) CHECK (premium_amount >= 0),
    payment_date DATE,
    FOREIGN KEY (policy_id) REFERENCES policies(policy_id)
);

CREATE TABLE claims (
    claim_id INT PRIMARY KEY,
    policy_id INT,
    claim_amount DECIMAL(12,2) CHECK (claim_amount >= 0),
    claim_date DATE,
    claim_status VARCHAR(20),
    FOREIGN KEY (policy_id) REFERENCES policies(policy_id)
);

-- 3. INSERT SAMPLE DATA

INSERT INTO customers VALUES
(1, 'Arun', '1990-05-10', 'Madurai'),
(2, 'Priya', '1985-08-20', 'Chennai'),
(3, 'Kavin', '2002-03-15', 'Salem'),
(4, 'Divya', '1970-11-01', 'Trichy'),
(5, 'Rahul', '1998-06-25', 'Coimbatore');

INSERT INTO products VALUES
(1, 'Health Insurance', 'Medical coverage'),
(2, 'Motor Insurance', 'Vehicle coverage'),
(3, 'Life Insurance', 'Life coverage'),
(4, 'Travel Insurance', 'Travel coverage');

INSERT INTO agents VALUES
(1, 'Meena', 'Madurai'),
(2, 'Ravi', 'Chennai'),
(3, 'Kumar', 'Salem'),
(4, 'Anitha', 'Trichy'),
(5, 'Suresh', 'Coimbatore');

INSERT INTO policies VALUES
(101, 'POL-1001', 1, 1, 1, '2026-01-01', '2027-01-05', 'ACTIVE'),
(102, 'POL-1002', 1, 2, 2, '2026-03-01', '2027-02-15', 'ACTIVE'),
(103, 'POL-1003', 2, 3, 1, '2026-05-10', '2028-05-09', 'ACTIVE'),
(104, 'POL-1004', 3, 2, 3, '2026-11-01', '2027-01-10', 'ACTIVE'),
(105, 'POL-1005', 4, 1, 2, '2025-12-01', '2026-12-20', 'EXPIRED'),
(106, 'POL-1006', 5, 4, 4, '2026-12-01', '2027-01-20', 'ACTIVE'),
(107, 'POL-1007', 2, 1, 5, '2026-12-10', '2027-12-09', 'ACTIVE'),
(108, 'POL-1008', 3, 3, 3, '2026-07-01', '2027-06-30', 'ACTIVE');

INSERT INTO premiums VALUES
(1, 101, 12000, '2026-01-01'),
(2, 102, 18000, '2026-03-01'),
(3, 103, 30000, '2026-05-10'),
(4, 104, 15000, '2026-11-01'),
(5, 105, 10000, '2025-12-01'),
(6, 106, 8000, '2026-12-01'),
(7, 107, 14000, '2026-12-10'),
(8, 108, 25000, '2026-07-01');

INSERT INTO claims VALUES
(1, 101, 5000, '2026-06-10', 'APPROVED'),
(2, 103, 20000, '2026-08-15', 'APPROVED'),
(3, 104, 12000, '2026-12-05', 'PENDING'),
(4, 105, 7000, '2026-04-12', 'APPROVED'),
(5, 107, 10000, '2026-12-15', 'PENDING'),
(6, 108, 20000, '2026-09-20', 'APPROVED');

-- REPORT DATE
SET @report_date = '2026-12-24';


-- 4. REPORT QUERIES

-- QUERY 1: POLICIES EXPIRING IN THE NEXT 30 DAYS

SELECT
    p.policy_number,
    c.customer_name,
    pr.product_name,
    p.end_date,
    DATEDIFF(p.end_date, @report_date) AS days_remaining,
    CONCAT('XXXX-XXXX-', SUBSTRING(p.policy_number, 9)) AS masked_policy
FROM policies p
INNER JOIN customers c
    ON p.customer_id = c.customer_id
INNER JOIN products pr
    ON p.product_id = pr.product_id
WHERE p.policy_status = 'ACTIVE'
AND p.end_date BETWEEN @report_date
AND DATE_ADD(@report_date, INTERVAL 30 DAY)
ORDER BY p.end_date;


-- QUERY 2: TOTAL PREMIUM COLLECTED PER PRODUCT

SELECT
    pr.product_name,
    SUM(pm.premium_amount) AS total_premium
FROM products pr
INNER JOIN policies p
    ON pr.product_id = p.product_id
INNER JOIN premiums pm
    ON p.policy_id = pm.policy_id
GROUP BY pr.product_id, pr.product_name
ORDER BY total_premium DESC;


-- QUERY 3: CUSTOMERS HAVING MORE THAN ONE ACTIVE POLICY

SELECT
    c.customer_id,
    c.customer_name,
    COUNT(p.policy_id) AS active_policy_count
FROM customers c
INNER JOIN policies p
    ON c.customer_id = p.customer_id
WHERE p.policy_status = 'ACTIVE'
GROUP BY c.customer_id, c.customer_name
HAVING COUNT(p.policy_id) > 1;


-- QUERY 4: CLAIM RATIO PER PRODUCT

-- Aggregate premiums and claims separately to avoid
-- duplicate totals when a policy has multiple claims.

SELECT
    pr.product_name,
    COALESCE(pm.total_premium, 0) AS total_premium,
    COALESCE(cl.total_claims, 0) AS total_claims,
    ROUND(
        COALESCE(cl.total_claims, 0) /
        NULLIF(pm.total_premium, 0) * 100, 2
    ) AS claim_ratio_percentage
FROM products pr
LEFT JOIN (
    SELECT
        p.product_id,
        SUM(pm.premium_amount) AS total_premium
    FROM policies p
    INNER JOIN premiums pm
        ON p.policy_id = pm.policy_id
    GROUP BY p.product_id
) pm
    ON pr.product_id = pm.product_id
LEFT JOIN (
    SELECT
        p.product_id,
        SUM(cl.claim_amount) AS total_claims
    FROM policies p
    INNER JOIN claims cl
        ON p.policy_id = cl.policy_id
    GROUP BY p.product_id
) cl
    ON pr.product_id = cl.product_id
ORDER BY pr.product_id;


-- QUERY 5: POLICIES WITHOUT ANY CLAIMS

SELECT
    p.policy_number,
    c.customer_name,
    pr.product_name
FROM policies p
INNER JOIN customers c
    ON p.customer_id = c.customer_id
INNER JOIN products pr
    ON p.product_id = pr.product_id
LEFT JOIN claims cl
    ON p.policy_id = cl.policy_id
WHERE cl.claim_id IS NULL;


-- QUERY 6: AVERAGE PREMIUM BY CUSTOMER AGE BAND

SELECT
    age_band,
    ROUND(AVG(premium_amount), 2) AS average_premium
FROM (
    SELECT
        CASE
            WHEN TIMESTAMPDIFF(YEAR, c.date_of_birth, @report_date)
                BETWEEN 18 AND 30 THEN '18-30'
            WHEN TIMESTAMPDIFF(YEAR, c.date_of_birth, @report_date)
                BETWEEN 31 AND 45 THEN '31-45'
            WHEN TIMESTAMPDIFF(YEAR, c.date_of_birth, @report_date)
                BETWEEN 46 AND 60 THEN '46-60'
            ELSE 'Other'
        END AS age_band,
        pm.premium_amount
    FROM customers c
    INNER JOIN policies p
        ON c.customer_id = p.customer_id
    INNER JOIN premiums pm
        ON p.policy_id = pm.policy_id
) AS age_details
WHERE age_band <> 'Other'
GROUP BY age_band
ORDER BY age_band;


-- QUERY 7: MONTH-WISE NEW POLICIES

SELECT
    DATE_FORMAT(start_date, '%Y-%m') AS policy_month,
    COUNT(*) AS new_policy_count
FROM policies
GROUP BY DATE_FORMAT(start_date, '%Y-%m')
ORDER BY policy_month;


-- QUERY 8: TOP 5 AGENTS BY TOTAL PREMIUM

SELECT
    a.agent_id,
    a.agent_name,
    SUM(pm.premium_amount) AS total_premium
FROM agents a
INNER JOIN policies p
    ON a.agent_id = p.agent_id
INNER JOIN premiums pm
    ON p.policy_id = pm.policy_id
GROUP BY a.agent_id, a.agent_name
ORDER BY total_premium DESC
LIMIT 5;








-- 7. DISPLAY TABLE DATA FOR VERIFICATION

SELECT * FROM customers;
SELECT * FROM products;
SELECT * FROM agents;
SELECT * FROM policies;
SELECT * FROM premiums;
SELECT * FROM claims;
