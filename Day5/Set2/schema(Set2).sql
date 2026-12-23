CREATE DATABASE bank_management;
USE bank_management;

CREATE TABLE customers (
    customer_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_name VARCHAR(100) NOT NULL,
    address VARCHAR(150) NOT NULL
) ENGINE=InnoDB;

CREATE TABLE branches (
    branch_id INT AUTO_INCREMENT PRIMARY KEY,
    branch_name VARCHAR(100) NOT NULL UNIQUE,
    relationship_manager VARCHAR(100) NOT NULL
) ENGINE=InnoDB;

CREATE TABLE accounts (
    account_id INT AUTO_INCREMENT PRIMARY KEY,
    account_number VARCHAR(20) NOT NULL UNIQUE,
    customer_id INT NOT NULL,
    branch_id INT NOT NULL,
    account_type VARCHAR(20) NOT NULL,
    balance DECIMAL(12,2) NOT NULL DEFAULT 0.00,
    opened_date DATE NOT NULL,
    CONSTRAINT chk_balance CHECK (balance >= 0),
    CONSTRAINT chk_account_type
        CHECK (account_type IN ('Savings','Current','Salary')),
    CONSTRAINT fk_customer
        FOREIGN KEY (customer_id)
        REFERENCES customers(customer_id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_branch
        FOREIGN KEY (branch_id)
        REFERENCES branches(branch_id)
        ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

-- Data type justification
-- Data type	Usage	Reason
-- INT	IDs	Efficient numeric identification
-- VARCHAR(100)	Names	Supports variable-length text
-- VARCHAR(150)	Address	Accommodates longer addresses
-- VARCHAR(20)	Account number	Preserves leading zeros and letters
-- DECIMAL(12,2)	Balance	Exact monetary values with two decimal places
-- DATE	Account opening date	Stores year, month and day
-- AUTO_INCREMENT	Primary keys	Automatically generates unique IDs