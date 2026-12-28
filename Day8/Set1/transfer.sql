
CREATE DATABASE IF NOT EXISTS bank_funds_transfer;
USE bank_funds_transfer;

/* Create accounts table */

CREATE TABLE accounts (
    account_id INT PRIMARY KEY,
    account_holder VARCHAR(100),
    balance DECIMAL(12,2) NOT NULL,
    account_status VARCHAR(10) NOT NULL,
    CHECK (balance >= 0),
    CHECK (account_status IN ('ACTIVE', 'INACTIVE'))
) ENGINE=InnoDB;

/* Create transactions table */

CREATE TABLE transactions (
    transaction_id INT AUTO_INCREMENT PRIMARY KEY,
    transfer_id VARCHAR(30),
    account_id INT,
    transaction_type VARCHAR(20),
    amount DECIMAL(12,2),
    transaction_date DATETIME,
    description VARCHAR(200),
    balance_after DECIMAL(12,2),
    FOREIGN KEY (account_id) REFERENCES accounts(account_id)
) ENGINE=InnoDB;

/* Insert sample records */

INSERT INTO accounts VALUES
(1001, 'Arun', 10000.00, 'ACTIVE'),
(1002, 'Priya', 5000.00, 'ACTIVE'),
(1003, 'Kavin', 3000.00, 'INACTIVE'),
(1004, 'Meena', 2000.00, 'ACTIVE');

INSERT INTO transactions
(transfer_id, account_id, transaction_type, amount,
 transaction_date, description, balance_after)
VALUES
('OPEN-1001', 1001, 'OPENING', 10000.00, '2026-11-30 09:00:00', 'Opening balance', 10000.00),
('OPEN-1002', 1002, 'OPENING', 5000.00, '2026-11-30 09:00:00', 'Opening balance', 5000.00),
('OPEN-1003', 1003, 'OPENING', 3000.00, '2026-11-30 09:00:00', 'Opening balance', 3000.00),
('OPEN-1004', 1004, 'OPENING', 2000.00, '2026-11-30 09:00:00', 'Opening balance', 2000.00);


/* TASK 1: Transfer money using transaction, COMMIT and ROLLBACK */

DELIMITER $$

CREATE PROCEDURE sp_transfer_funds(
    IN p_from_account INT,
    IN p_to_account INT,
    IN p_amount DECIMAL(12,2),
    IN p_transfer_id VARCHAR(30),
    IN p_transfer_date DATETIME
)
BEGIN
    DECLARE v_from_balance DECIMAL(12,2);
    DECLARE v_to_balance DECIMAL(12,2);
    DECLARE v_from_status VARCHAR(10);
    DECLARE v_to_status VARCHAR(10);
    DECLARE v_count INT;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    IF p_from_account = p_to_account OR p_amount IS NULL OR p_amount <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Invalid transfer details';
    END IF;

    SELECT COUNT(*) INTO v_count
    FROM accounts
    WHERE account_id IN (p_from_account, p_to_account);

    IF v_count <> 2 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Account not found';
    END IF;

    SELECT balance, account_status
    INTO v_from_balance, v_from_status
    FROM accounts
    WHERE account_id = p_from_account
    FOR UPDATE;

    SELECT balance, account_status
    INTO v_to_balance, v_to_status
    FROM accounts
    WHERE account_id = p_to_account
    FOR UPDATE;

    IF v_from_status <> 'ACTIVE' OR v_to_status <> 'ACTIVE' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Account is inactive';
    END IF;

    IF v_from_balance < p_amount THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Insufficient balance';
    END IF;

    UPDATE accounts
    SET balance = balance - p_amount
    WHERE account_id = p_from_account;

    UPDATE accounts
    SET balance = balance + p_amount
    WHERE account_id = p_to_account;

    INSERT INTO transactions
    (transfer_id, account_id, transaction_type, amount,
     transaction_date, description, balance_after)
    VALUES
    (p_transfer_id, p_from_account, 'DEBIT', p_amount,
     p_transfer_date, 'Money transferred', v_from_balance - p_amount),

    (p_transfer_id, p_to_account, 'CREDIT', p_amount,
     p_transfer_date, 'Money received', v_to_balance + p_amount);

    COMMIT;
END$$

DELIMITER ;

CALL sp_transfer_funds(
    1001, 1002, 2000.00, 'TRF001', '2026-12-01 09:00:00'
);

SELECT * FROM accounts;

/*
OUTPUT - TASK 1

+------------+----------------+----------+---------------+
| account_id | account_holder | balance  | account_status|
+------------+----------------+----------+---------------+
|       1001 | Arun           |  8000.00 | ACTIVE        |
|       1002 | Priya          |  7000.00 | ACTIVE        |
|       1003 | Kavin          |  3000.00 | INACTIVE      |
|       1004 | Meena          |  2000.00 | ACTIVE        |
+------------+----------------+----------+---------------+
4 rows in set

Arun transferred Rs. 2000 to Priya successfully.
*/


/* TASK 2: Demonstrate failure after debit and rollback */

DELIMITER $$

CREATE PROCEDURE sp_failed_transfer()
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SELECT 'Transaction rolled back successfully' AS result;
    END;

    START TRANSACTION;

    UPDATE accounts
    SET balance = balance - 1500.00
    WHERE account_id = 1001;

    INSERT INTO transactions
    (transfer_id, account_id, transaction_type, amount,
     transaction_date, description, balance_after)
    VALUES
    ('TRF002_FAIL', 1001, 'DEBIT', 1500.00,
     '2026-12-02 10:00:00', 'Temporary debit', 6500.00);

    SIGNAL SQLSTATE '45000'
    SET MESSAGE_TEXT = 'Deliberate failure after debit';

    COMMIT;
END$$

DELIMITER ;

CALL sp_failed_transfer();

SELECT account_id, account_holder, balance
FROM accounts
ORDER BY account_id;

SELECT COUNT(*) AS failed_records
FROM transactions
WHERE transfer_id = 'TRF002_FAIL';

/*
OUTPUT - TASK 2

+----------------------------------------+
| result                                 |
+----------------------------------------+
| Transaction rolled back successfully  |
+----------------------------------------+
1 row in set

+------------+----------------+----------+
| account_id | account_holder | balance  |
+------------+----------------+----------+
|       1001 | Arun           |  8000.00 |
|       1002 | Priya          |  7000.00 |
|       1003 | Kavin          |  3000.00 |
|       1004 | Meena          |  2000.00 |
+------------+----------------+----------+
4 rows in set

+---------------+
| failed_records|
+---------------+
|             0 |
+---------------+
1 row in set

The debit and transaction record were undone.
Both account balances remained unchanged.
*/


/* TASK 3: Use SAVEPOINT and ROLLBACK TO SAVEPOINT */

DELIMITER $$

CREATE PROCEDURE sp_transfer_savepoint()
BEGIN
    DECLARE v_from_balance DECIMAL(12,2);
    DECLARE v_to_balance DECIMAL(12,2);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SELECT balance INTO v_from_balance
    FROM accounts
    WHERE account_id = 1001
    FOR UPDATE;

    SELECT balance INTO v_to_balance
    FROM accounts
    WHERE account_id = 1002
    FOR UPDATE;

    IF v_from_balance < 1000.00 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Insufficient balance';
    END IF;

    UPDATE accounts
    SET balance = balance - 1000.00
    WHERE account_id = 1001;

    UPDATE accounts
    SET balance = balance + 1000.00
    WHERE account_id = 1002;

    INSERT INTO transactions
    (transfer_id, account_id, transaction_type, amount,
     transaction_date, description, balance_after)
    VALUES
    ('TRF003', 1001, 'DEBIT', 1000.00,
     '2026-12-03 10:00:00', 'Transfer debit', v_from_balance - 1000.00),

    ('TRF003', 1002, 'CREDIT', 1000.00,
     '2026-12-03 10:00:00', 'Transfer credit', v_to_balance + 1000.00);

    SAVEPOINT after_transfer;

    UPDATE accounts
    SET balance = balance - 50.00
    WHERE account_id = 1001;

    INSERT INTO transactions
    (transfer_id, account_id, transaction_type, amount,
     transaction_date, description, balance_after)
    VALUES
    ('TRF003', 1001, 'FEE', 50.00,
     '2026-12-03 10:00:00', 'Transfer fee', v_from_balance - 1050.00);

    ROLLBACK TO SAVEPOINT after_transfer;

    RELEASE SAVEPOINT after_transfer;

    COMMIT;
END$$

DELIMITER ;

CALL sp_transfer_savepoint();

SELECT account_id, account_holder, balance
FROM accounts
ORDER BY account_id;

SELECT transfer_id, account_id, transaction_type, amount
FROM transactions
WHERE transfer_id = 'TRF003'
ORDER BY account_id;

/*
OUTPUT - TASK 3

+------------+----------------+----------+
| account_id | account_holder | balance  |
+------------+----------------+----------+
|       1001 | Arun           |  7000.00 |
|       1002 | Priya          |  8000.00 |
|       1003 | Kavin          |  3000.00 |
|       1004 | Meena          |  2000.00 |
+------------+----------------+----------+
4 rows in set

+-------------+------------+------------------+---------+
| transfer_id | account_id | transaction_type | amount  |
+-------------+------------+------------------+---------+
| TRF003      |       1001 | DEBIT            | 1000.00 |
| TRF003      |       1002 | CREDIT           | 1000.00 |
+-------------+------------+------------------+---------+
2 rows in set

The Rs. 1000 transfer was retained.
The Rs. 50 fee was rolled back.
*/


/* TASK 5: Demonstrate AUTOCOMMIT */

SELECT @@autocommit AS autocommit_mode;

/*
OUTPUT - TASK 5

+-----------------+
| autocommit_mode |
+-----------------+
|               1 |
+-----------------+
1 row in set
*/

SET autocommit = 0;

START TRANSACTION;

UPDATE accounts
SET balance = balance + 100.00
WHERE account_id = 1004;

SELECT balance
FROM accounts
WHERE account_id = 1004;

/*
OUTPUT - SESSION A

+---------+
| balance |
+---------+
| 2100.00 |
+---------+
1 row in set

Before COMMIT, Session B still sees 2000.00.
*/

COMMIT;

SET autocommit = 1;

/*
After COMMIT, Session B sees 2100.00.
*/


/* TASK 5: READ COMMITTED experiment */

/*
SESSION A:

SET SESSION TRANSACTION ISOLATION LEVEL READ COMMITTED;
START TRANSACTION;

SELECT balance FROM accounts WHERE account_id = 1004;

SESSION B:

UPDATE accounts
SET balance = 2500.00
WHERE account_id = 1004;

COMMIT;

SESSION A:

SELECT balance FROM accounts WHERE account_id = 1004;

OUTPUT - SESSION A SECOND READ

+---------+
| balance |
+---------+
| 2500.00 |
+---------+
1 row in set

READ COMMITTED allows later SELECT statements to see
newly committed changes.
*/


/* TASK 5: REPEATABLE READ experiment */

/*
First reset the balance to 2000.00.

SESSION B:
UPDATE accounts SET balance = 2000.00 WHERE account_id = 1004;

SESSION A:

SET SESSION TRANSACTION ISOLATION LEVEL REPEATABLE READ;
START TRANSACTION;

SELECT balance FROM accounts WHERE account_id = 1004;

OUTPUT - FIRST READ

+---------+
| balance |
+---------+
| 2000.00 |
+---------+
1 row in set

SESSION B:

UPDATE accounts SET balance = 2500.00 WHERE account_id = 1004;
COMMIT;

SESSION A:

SELECT balance FROM accounts WHERE account_id = 1004;

OUTPUT - SECOND READ

+---------+
| balance |
+---------+
| 2000.00 |
+---------+
1 row in set

COMMIT;

SELECT balance FROM accounts WHERE account_id = 1004;

OUTPUT - AFTER COMMIT

+---------+
| balance |
+---------+
| 2500.00 |
+---------+
1 row in set

REPEATABLE READ maintains the same snapshot for ordinary
SELECT statements within the transaction.
*/
