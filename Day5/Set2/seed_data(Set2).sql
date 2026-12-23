USE bank_management;

INSERT INTO customers
(customer_name, address) VALUES
('Arun', 'Madurai'),
('Priya', 'Chennai'),
('Kavin', 'Salem'),
('Divya', 'Trichy');

INSERT INTO branches
(branch_name, relationship_manager) VALUES
('Madurai Main', 'Ravi'),
('Chennai Central', 'Meena'),
('Salem North', 'Suresh'),
('Trichy East', 'Lakshmi');

INSERT INTO accounts
(account_number, customer_id, branch_id,
 account_type, balance, opened_date) VALUES
('ACC101', 1, 1, 'Savings', 50000, '2026-10-05'),
('ACC102', 2, 2, 'Current', 85000, '2026-10-12'),
('ACC103', 3, 3, 'Savings', 35000, '2026-09-15'),
('ACC104', 4, 4, 'Salary', 65000, '2026-11-02'),
('ACC105', 1, 1, 'Current', 95000, '2026-12-01');

SELECT * FROM customers;
SELECT * FROM branches;
SELECT * FROM accounts;