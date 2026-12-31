
CREATE DATABASE IF NOT EXISTS insurance_premium_processing;
USE insurance_premium_processing;

DROP VIEW IF EXISTS vw_policy_due;

DROP TABLE IF EXISTS policy_audit;
DROP TABLE IF EXISTS claims;
DROP TABLE IF EXISTS policies;
DROP TABLE IF EXISTS customers;

CREATE TABLE customers (
    customer_id INT PRIMARY KEY,
    customer_name VARCHAR(100) NOT NULL,
    phone VARCHAR(15),
    email VARCHAR(100)
) ENGINE=InnoDB;

CREATE TABLE policies (
    policy_id INT PRIMARY KEY,
    customer_id INT,
    policy_number VARCHAR(30) UNIQUE,
    policy_type VARCHAR(50),
    premium_amount DECIMAL(10,2),
    premium_due_date DATE,
    policy_expiry_date DATE,
    policy_status VARCHAR(20) DEFAULT 'ACTIVE',
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
) ENGINE=InnoDB;

CREATE TABLE claims (
    claim_id INT PRIMARY KEY,
    policy_id INT,
    claim_amount DECIMAL(10,2),
    claim_status VARCHAR(20),
    FOREIGN KEY (policy_id) REFERENCES policies(policy_id)
) ENGINE=InnoDB;

CREATE TABLE policy_audit (
    audit_id INT PRIMARY KEY AUTO_INCREMENT,
    policy_id INT,
    action_description VARCHAR(200),
    action_date DATE,
    FOREIGN KEY (policy_id) REFERENCES policies(policy_id)
) ENGINE=InnoDB;

INSERT INTO customers VALUES
(1, 'Arun', '9876543210', 'arun@gmail.com'),
(2, 'Priya', '9876543211', 'priya@gmail.com'),
(3, 'Kavin', '9876543212', 'kavin@gmail.com'),
(4, 'Divya', '9876543213', 'divya@gmail.com'),
(5, 'Rahul', '9876543214', 'rahul@gmail.com');

INSERT INTO policies VALUES
(101, 1, 'POL1001', 'Health', 12000, '2026-12-20', '2027-01-05', 'ACTIVE'),
(102, 2, 'POL1002', 'Life', 18000, '2027-01-10', '2027-01-15', 'ACTIVE'),
(103, 3, 'POL1003', 'Motor', 15000, '2026-12-15', '2027-02-10', 'ACTIVE'),
(104, 4, 'POL1004', 'Health', 20000, '2027-01-20', '2027-01-25', 'ACTIVE'),
(105, 5, 'POL1005', 'Travel', 8000, '2026-12-10', '2027-03-15', 'ACTIVE'),
(106, 1, 'POL1006', 'Motor', 14000, '2027-02-10', '2027-02-20', 'ACTIVE');

INSERT INTO claims VALUES
(1, 101, 5000, 'APPROVED'),
(2, 102, 3000, 'PENDING'),
(3, 103, 4000, 'REJECTED'),
(4, 104, 6000, 'APPROVED');

-- TASK 1: Create a view for policies due within 30 days.

CREATE VIEW vw_policy_due AS
SELECT
    p.policy_id,
    p.policy_number,
    c.customer_name,
    p.policy_type,
    p.premium_amount,
    p.premium_due_date,
    p.policy_status
FROM policies p
JOIN customers c
ON p.customer_id = c.customer_id
WHERE p.premium_due_date BETWEEN CURRENT_DATE
AND DATE_ADD(CURRENT_DATE, INTERVAL 30 DAY);

SELECT * FROM vw_policy_due
ORDER BY premium_due_date;

/*
OUTPUT

+-----------+--------------+---------------+-------------+----------------+-----------------+--------------+
| policy_id | policy_number| customer_name | policy_type | premium_amount | premium_due_date| policy_status|
+-----------+--------------+---------------+-------------+----------------+-----------------+--------------+
|       102 | POL1002      | Priya         | Life        |       18000.00| 2027-01-10      | ACTIVE       |
|       104 | POL1004      | Divya         | Health      |       20000.00| 2027-01-20      | ACTIVE       |
+-----------+--------------+---------------+-------------+----------------+-----------------+--------------+
2 rows in set
*/
