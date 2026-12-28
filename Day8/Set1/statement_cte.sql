
USE bank_funds_transfer;

/* TASK 4: Monthly statement using CTE, ROW_NUMBER and LAG */

WITH transaction_history AS
(
    SELECT
        transaction_id,
        transfer_id,
        account_id,
        transaction_type,
        amount,
        transaction_date,
        balance_after,

        LAG(balance_after) OVER
        (
            PARTITION BY account_id
            ORDER BY transaction_date, transaction_id
        ) AS previous_balance

    FROM transactions
),

monthly_statement AS
(
    SELECT
        ROW_NUMBER() OVER
        (
            PARTITION BY account_id
            ORDER BY transaction_date, transaction_id
        ) AS row_num,

        account_id,
        transfer_id,
        transaction_type,
        amount,
        previous_balance,
        balance_after,
        transaction_date

    FROM transaction_history

    WHERE transaction_date >= '2026-12-01'
      AND transaction_date < '2027-01-01'
)

SELECT
    account_id,
    row_num,
    transfer_id,
    transaction_type,
    amount,
    previous_balance,
    balance_after,
    transaction_date
FROM monthly_statement
WHERE account_id IN (1001, 1002)
ORDER BY account_id, row_num;

/*
OUTPUT - TASK 4

+------------+---------+-------------+------------------+---------+------------------+---------------+---------------------+
| account_id | row_num | transfer_id | transaction_type | amount  | previous_balance | balance_after | transaction_date    |
+------------+---------+-------------+------------------+---------+------------------+---------------+---------------------+
|       1001 |       1 | TRF001      | DEBIT            | 2000.00 |         10000.00 |       8000.00 | 2026-12-01 09:00:00 |
|       1001 |       2 | TRF003      | DEBIT            | 1000.00 |          8000.00 |       7000.00 | 2026-12-03 10:00:00 |
|       1002 |       1 | TRF001      | CREDIT           | 2000.00 |          5000.00 |       7000.00 | 2026-12-01 09:00:00 |
|       1002 |       2 | TRF003      | CREDIT           | 1000.00 |          7000.00 |       8000.00 | 2026-12-03 10:00:00 |
+------------+---------+-------------+------------------+---------+------------------+---------------+---------------------+
4 rows in set

ROW_NUMBER numbers each account's monthly transactions.
LAG displays the previous transaction's balance.
*/
