DROP DATABASE IF EXISTS bank_loan_portfolio;
CREATE DATABASE bank_loan_portfolio;
USE bank_loan_portfolio;



-- 1. BRANCHES TABLE

CREATE TABLE branches (
    branch_id INT PRIMARY KEY,
    branch_name VARCHAR(100) NOT NULL,
    city VARCHAR(50) NOT NULL
);


-- 2. CUSTOMERS TABLE

CREATE TABLE customers (
    customer_id INT PRIMARY KEY,
    customer_name VARCHAR(100) NOT NULL,
    city VARCHAR(50)
);


-- 3. LOANS TABLE

CREATE TABLE loans (
    loan_id INT PRIMARY KEY,
    customer_id INT NOT NULL,
    branch_id INT NOT NULL,
    loan_type VARCHAR(50),
    loan_amount DECIMAL(12,2) NOT NULL,
    interest_rate DECIMAL(5,2),
    loan_date DATE,
    loan_status VARCHAR(20),
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    FOREIGN KEY (branch_id) REFERENCES branches(branch_id)
);


-- 4. REPAYMENTS TABLE

CREATE TABLE repayments (
    repayment_id INT PRIMARY KEY,
    loan_id INT NOT NULL,
    installment_no INT NOT NULL,
    due_date DATE NOT NULL,
    payment_date DATE,
    amount DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (loan_id) REFERENCES loans(loan_id)
);


-- 5. GUARANTORS TABLE

CREATE TABLE guarantors (
    guarantor_id INT PRIMARY KEY,
    loan_id INT NOT NULL,
    guarantor_customer_id INT NOT NULL,
    relationship VARCHAR(50),
    FOREIGN KEY (loan_id) REFERENCES loans(loan_id),
    FOREIGN KEY (guarantor_customer_id) REFERENCES customers(customer_id)
);



-- BRANCHES

INSERT INTO branches VALUES
(1, 'Chennai Main Branch', 'Chennai'),
(2, 'Madurai Branch', 'Madurai'),
(3, 'Trichy Branch', 'Trichy'),
(4, 'Coimbatore Branch', 'Coimbatore');


-- CUSTOMERS

INSERT INTO customers VALUES
(1, 'Arun', 'Chennai'),
(2, 'Priya', 'Madurai'),
(3, 'Kavin', 'Salem'),
(4, 'Divya', 'Trichy'),
(5, 'Rahul', 'Coimbatore'),
(6, 'Meena', 'Chennai');


-- LOANS

INSERT INTO loans VALUES
(101, 1, 1, 'Home Loan', 500000.00, 8.50, '2026-01-10', 'ACTIVE'),
(102, 1, 2, 'Car Loan', 300000.00, 9.00, '2026-03-15', 'ACTIVE'),
(103, 2, 1, 'Business Loan', 700000.00, 10.00, '2026-02-05', 'ACTIVE'),
(104, 3, 2, 'Personal Loan', 250000.00, 11.00, '2026-04-12', 'ACTIVE'),
(105, 4, 3, 'Home Loan', 600000.00, 8.75, '2026-05-20', 'ACTIVE'),
(106, 5, 3, 'Car Loan', 400000.00, 9.25, '2026-06-10', 'ACTIVE'),
(107, 6, 1, 'Education Loan', 200000.00, 7.50, '2026-07-01', 'ACTIVE');


-- REPAYMENTS

INSERT INTO repayments VALUES
(1, 101, 1, '2026-08-15', NULL, 10000.00),
(2, 101, 2, '2026-09-15', NULL, 10000.00),
(3, 101, 3, '2026-10-15', NULL, 10000.00),
(4, 101, 4, '2026-11-15', NULL, 10000.00),
(5, 101, 5, '2026-12-15', '2026-12-14', 10000.00),

(6, 102, 1, '2026-11-15', '2026-11-14', 8000.00),
(7, 102, 2, '2026-12-15', '2026-12-12', 8000.00),

(8, 103, 1, '2026-10-05', NULL, 15000.00),
(9, 103, 2, '2026-11-05', NULL, 15000.00),
(10, 103, 3, '2026-12-05', NULL, 15000.00),

(11, 104, 1, '2026-11-12', '2026-11-10', 7000.00),
(12, 104, 2, '2026-12-12', NULL, 7000.00),

(13, 105, 1, '2026-10-20', '2026-10-18', 12000.00),
(14, 105, 2, '2026-11-20', '2026-11-19', 12000.00),
(15, 105, 3, '2026-12-20', '2026-12-18', 12000.00),

(16, 106, 1, '2026-11-10', NULL, 9000.00),
(17, 106, 2, '2026-12-10', NULL, 9000.00);


-- GUARANTORS

INSERT INTO guarantors VALUES
(1, 101, 2, 'Friend'),
(2, 103, 1, 'Relative'),
(3, 104, 5, 'Friend'),
(4, 105, 3, 'Relative'),
(5, 106, 6, 'Colleague');


-- REPORT DATE

SET @report_date = '2026-12-24';


-- =====================================================
-- TASK 1: TEN QUESTIONS USING JOINS
-- =====================================================

-- QUERY 1: LOANS OVERDUE BY MORE THAN THREE INSTALLMENTS

SELECT
    l.loan_id,
    c.customer_name,
    COUNT(r.repayment_id) AS overdue_installments
FROM loans l
INNER JOIN customers c
    ON l.customer_id = c.customer_id
INNER JOIN repayments r
    ON l.loan_id = r.loan_id
WHERE r.payment_date IS NULL
AND r.due_date < @report_date
GROUP BY l.loan_id, c.customer_name
HAVING COUNT(r.repayment_id) > 3;


-- QUERY 2: CUSTOMERS WITH LOANS IN MORE THAN ONE BRANCH

SELECT
    c.customer_id,
    c.customer_name,
    COUNT(DISTINCT l.branch_id) AS total_branches
FROM customers c
INNER JOIN loans l
    ON c.customer_id = l.customer_id
GROUP BY c.customer_id, c.customer_name
HAVING COUNT(DISTINCT l.branch_id) > 1;


-- QUERY 3: GUARANTORS WHO ARE ALSO BORROWERS

SELECT DISTINCT
    g.guarantor_customer_id,
    gc.customer_name AS guarantor_name,
    l2.loan_id AS borrower_loan_id
FROM guarantors g
INNER JOIN customers gc
    ON g.guarantor_customer_id = gc.customer_id
INNER JOIN loans l2
    ON gc.customer_id = l2.customer_id;


-- QUERY 4: BRANCHES WITH NO LOANS

SELECT
    b.branch_id,
    b.branch_name
FROM branches b
LEFT JOIN loans l
    ON b.branch_id = l.branch_id
WHERE l.loan_id IS NULL;


-- QUERY 5: LOAN DETAILS WITH CUSTOMER AND BRANCH

SELECT
    l.loan_id,
    c.customer_name,
    b.branch_name,
    l.loan_type,
    l.loan_amount,
    l.loan_status
FROM loans l
INNER JOIN customers c
    ON l.customer_id = c.customer_id
INNER JOIN branches b
    ON l.branch_id = b.branch_id;


-- QUERY 6: ALL CUSTOMERS AND THEIR LOANS

SELECT
    c.customer_id,
    c.customer_name,
    l.loan_id,
    l.loan_amount
FROM customers c
LEFT JOIN loans l
    ON c.customer_id = l.customer_id;


-- QUERY 7: REPAYMENT DETAILS WITH LOAN AND CUSTOMER

SELECT
    r.repayment_id,
    l.loan_id,
    c.customer_name,
    r.installment_no,
    r.due_date,
    r.payment_date,
    r.amount
FROM repayments r
INNER JOIN loans l
    ON r.loan_id = l.loan_id
INNER JOIN customers c
    ON l.customer_id = c.customer_id;


-- QUERY 8: BRANCH-WISE TOTAL LOAN AMOUNT

SELECT
    b.branch_name,
    COUNT(l.loan_id) AS total_loans,
    COALESCE(SUM(l.loan_amount), 0) AS total_loan_amount
FROM branches b
LEFT JOIN loans l
    ON b.branch_id = l.branch_id
GROUP BY b.branch_id, b.branch_name;


-- QUERY 9: LOANS WITHOUT ANY REPAYMENT RECORD

SELECT
    l.loan_id,
    c.customer_name,
    l.loan_amount
FROM loans l
INNER JOIN customers c
    ON l.customer_id = c.customer_id
LEFT JOIN repayments r
    ON l.loan_id = r.loan_id
WHERE r.repayment_id IS NULL;


-- QUERY 10: LOAN DETAILS WITH GUARANTOR DETAILS

SELECT
    l.loan_id,
    borrower.customer_name AS borrower_name,
    guarantor.customer_name AS guarantor_name,
    g.relationship,
    l.loan_amount
FROM loans l
INNER JOIN customers borrower
    ON l.customer_id = borrower.customer_id
INNER JOIN guarantors g
    ON l.loan_id = g.loan_id
INNER JOIN customers guarantor
    ON g.guarantor_customer_id = guarantor.customer_id;


-- =====================================================
-- TASK 2: CORRELATED AND UNCORRELATED SUBQUERIES
-- =====================================================

-- QUERY 11: CORRELATED SUBQUERY
-- CUSTOMERS WHOSE TOTAL LOAN EXPOSURE IN A BRANCH
-- IS GREATER THAN THE BRANCH AVERAGE CUSTOMER EXPOSURE

SELECT
    c.customer_id,
    c.customer_name,
    l.branch_id,
    SUM(l.loan_amount) AS total_loan_exposure
FROM customers c
INNER JOIN loans l
    ON c.customer_id = l.customer_id
GROUP BY c.customer_id, c.customer_name, l.branch_id
HAVING SUM(l.loan_amount) > (
    SELECT AVG(customer_exposure)
    FROM (
        SELECT
            SUM(l2.loan_amount) AS customer_exposure
        FROM loans l2
        WHERE l2.branch_id = l.branch_id
        GROUP BY l2.customer_id
    ) AS branch_customers
);


-- QUERY 12: UNCORRELATED SUBQUERY
-- CUSTOMERS WHOSE TOTAL LOAN EXPOSURE IN A BRANCH
-- IS GREATER THAN THE BRANCH AVERAGE CUSTOMER EXPOSURE

SELECT
    c.customer_id,
    c.customer_name,
    l.branch_id,
    SUM(l.loan_amount) AS total_loan_exposure
FROM customers c
INNER JOIN loans l
    ON c.customer_id = l.customer_id
GROUP BY c.customer_id, c.customer_name, l.branch_id
HAVING SUM(l.loan_amount) > (
    SELECT AVG(branch_customer_exposure)
    FROM (
        SELECT
            l2.branch_id,
            l2.customer_id,
            SUM(l2.loan_amount) AS branch_customer_exposure
        FROM loans l2
        GROUP BY l2.branch_id, l2.customer_id
    ) AS exposure
    WHERE exposure.branch_id = l.branch_id
);


-- =====================================================
-- TASK 3: EXISTS AND NOT EXISTS
-- =====================================================

-- QUERY 13: CUSTOMERS WITH A LOAN BUT NO REPAYMENT
-- IN THE LAST 60 DAYS

SELECT
    c.customer_id,
    c.customer_name
FROM customers c
WHERE EXISTS (
    SELECT 1
    FROM loans l
    WHERE l.customer_id = c.customer_id
)
AND NOT EXISTS (
    SELECT 1
    FROM loans l
    INNER JOIN repayments r
        ON l.loan_id = r.loan_id
    WHERE l.customer_id = c.customer_id
    AND r.payment_date BETWEEN
        DATE_SUB(@report_date, INTERVAL 60 DAY)
        AND @report_date
);


-- =====================================================
-- TASK 4: NESTED SUBQUERY
-- =====================================================

-- QUERY 14: BRANCHES WHOSE HIGHEST LOAN IS GREATER
-- THAN THE AVERAGE OF ALL BRANCH MAXIMUM LOANS

SELECT
    b.branch_id,
    b.branch_name,
    (
        SELECT MAX(l.loan_amount)
        FROM loans l
        WHERE l.branch_id = b.branch_id
    ) AS highest_loan
FROM branches b
WHERE (
    SELECT MAX(l.loan_amount)
    FROM loans l
    WHERE l.branch_id = b.branch_id
) > (
    SELECT AVG(branch_maximum)
    FROM (
        SELECT
            MAX(l2.loan_amount) AS branch_maximum
        FROM loans l2
        GROUP BY l2.branch_id
    ) AS branch_totals
);


-- =====================================================
-- TASK 5: JOIN AND SUBQUERY JUSTIFICATION
-- =====================================================

/*
QUERY 1 - INNER JOIN:
Used to retrieve loans with matching customer and repayment
records. GROUP BY and HAVING identify loans with more than
three overdue instalments.

QUERY 2 - INNER JOIN:
Used to connect customers and their loans. COUNT(DISTINCT)
counts the different branches in which each customer has loans.

QUERY 3 - SELF-RELATIONSHIP USING JOINS:
The guarantor customer is joined with the customers table
and loans table to identify guarantors who are also borrowers.

QUERY 4 - LEFT JOIN:
Used to retain every branch. IS NULL identifies branches
that do not have any loans.

QUERY 5 - INNER JOIN:
Used to retrieve matching loan, customer and branch details.

QUERY 6 - LEFT JOIN:
Used to display all customers, including customers who
do not have any loans.

QUERY 7 - INNER JOIN:
Used to display repayment records with their corresponding
loan and customer details.

QUERY 8 - LEFT JOIN:
Used to display every branch, including branches without
loans. COALESCE displays zero instead of NULL.

QUERY 9 - LEFT JOIN:
Used to find loans without repayment records by checking
for NULL repayment IDs.

QUERY 10 - INNER JOIN:
Used to retrieve borrower and guarantor information from
the related customer and guarantor records.

QUERY 11 - CORRELATED SUBQUERY:
The inner query refers to the branch_id of the outer query.
It calculates the average customer loan exposure separately
for the current branch.

QUERY 12 - UNCORRELATED SUBQUERY:
The inner derived table calculates customer exposure for
each branch. The outer comparison uses the branch ID to
select the corresponding branch average.

QUERY 13 - EXISTS AND NOT EXISTS:
EXISTS confirms that the customer has at least one loan.
NOT EXISTS checks that the customer has no repayment
record within the last 60 days.

QUERY 14 - NESTED SUBQUERY:
The inner query calculates the maximum loan amount for
each branch. The outer comparison checks whether that
maximum is greater than the average of all branch maximums.

GENERAL COMPARISON:

INNER JOIN:
Returns only matching records from the joined tables.

LEFT JOIN:
Returns all records from the left table and matching
records from the right table.

SELF JOIN:
Joins a table with itself to compare related records.

CORRELATED SUBQUERY:
Depends on a value from the outer query and is evaluated
in relation to the outer query's rows.

UNCORRELATED SUBQUERY:
Does not depend on the outer query and can be evaluated
independently.

EXISTS:
Checks whether a subquery returns at least one row.

NOT EXISTS:
Checks whether a subquery returns no rows.

NESTED SUBQUERY:
Uses one subquery inside another to perform multiple
levels of filtering or calculation.

*/


SELECT * FROM branches;
SELECT * FROM customers;
SELECT * FROM loans;
SELECT * FROM repayments;
SELECT * FROM guarantors;

