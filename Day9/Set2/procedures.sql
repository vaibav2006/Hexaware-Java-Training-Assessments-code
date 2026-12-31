
USE insurance_premium_processing;

-- TASK 2: Function for premium calculation.

DROP FUNCTION IF EXISTS fn_premium_with_no_claim_discount;

DELIMITER //

CREATE FUNCTION fn_premium_with_no_claim_discount(
    p_premium DECIMAL(10,2),
    p_claim_count INT
)
RETURNS DECIMAL(10,2)
DETERMINISTIC
NO SQL
BEGIN
    IF p_claim_count = 0 THEN
        RETURN p_premium * 0.90;
    ELSE
        RETURN p_premium;
    END IF;
END //

DELIMITER ;

DROP PROCEDURE IF EXISTS sp_renew_policy;

DELIMITER //

CREATE PROCEDURE sp_renew_policy(
    IN p_policy_id INT
)
BEGIN
    DECLARE v_status VARCHAR(20);
    DECLARE v_claim_count INT;
    DECLARE v_pending_count INT;
    DECLARE v_premium DECIMAL(10,2);
    DECLARE v_new_premium DECIMAL(10,2);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SELECT policy_status, premium_amount
    INTO v_status, v_premium
    FROM policies
    WHERE policy_id = p_policy_id
    FOR UPDATE;

    IF v_status <> 'ACTIVE' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Policy is not active';
    END IF;

    SELECT COUNT(*) INTO v_pending_count
    FROM claims
    WHERE policy_id = p_policy_id
    AND claim_status = 'PENDING';

    IF v_pending_count > 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Policy has a pending claim';
    END IF;

    SELECT COUNT(*) INTO v_claim_count
    FROM claims
    WHERE policy_id = p_policy_id;

    SET v_new_premium =
        fn_premium_with_no_claim_discount(v_premium, v_claim_count);

    UPDATE policies
    SET premium_amount = v_new_premium,
        premium_due_date = DATE_ADD(premium_due_date, INTERVAL 1 YEAR),
        policy_expiry_date = DATE_ADD(policy_expiry_date, INTERVAL 1 YEAR)
    WHERE policy_id = p_policy_id;

    INSERT INTO policy_audit
    (policy_id, action_description, action_date)
    VALUES
    (p_policy_id, 'Policy renewed successfully', CURRENT_DATE);

    COMMIT;
END //

DELIMITER ;


CALL sp_renew_policy(103);

SELECT policy_id, policy_number, premium_amount,
       premium_due_date, policy_expiry_date
FROM policies
WHERE policy_id = 103;

/*
OUTPUT

+-----------+--------------+----------------+-----------------+-------------------+
| policy_id | policy_number| premium_amount | premium_due_date| policy_expiry_date|
+-----------+--------------+----------------+-----------------+-------------------+
|       103 | POL1003      |       15000.00 | 2027-12-15      | 2028-02-10        |
+-----------+--------------+----------------+-----------------+-------------------+
1 row in set
*/

SELECT * FROM policy_audit;

/*
OUTPUT

+----------+-----------+-----------------------------+-------------+
| audit_id | policy_id | action_description          | action_date |
+----------+-----------+-----------------------------+-------------+
|        1 |       103 | Policy renewed successfully | 2026-12-31  |
+----------+-----------+-----------------------------+-------------+
1 row in set
*/

-- Failed renewal: Policy 102 has a pending claim.

CALL sp_renew_policy(102);

/*
OUTPUT

ERROR 1644 (45000):
Policy has a pending claim

*/

-- TASK 3: Use the function in a premium report.

SELECT
    p.policy_id,
    p.policy_number,
    c.customer_name,
    p.premium_amount,
    COUNT(cl.claim_id) AS claim_count,
    fn_premium_with_no_claim_discount(
        p.premium_amount,
        COUNT(cl.claim_id)
    ) AS premium_after_discount
FROM policies p
JOIN customers c
ON p.customer_id = c.customer_id
LEFT JOIN claims cl
ON p.policy_id = cl.policy_id
GROUP BY
    p.policy_id,
    p.policy_number,
    c.customer_name,
    p.premium_amount
ORDER BY p.policy_id;

/*
OUTPUT

+-----------+--------------+---------------+----------------+-------------+------------------------+
| policy_id | policy_number| customer_name | premium_amount | claim_count | premium_after_discount |
+-----------+--------------+---------------+----------------+-------------+------------------------+
|       101 | POL1001      | Arun          |       12000.00 |           1 |               12000.00 |
|       102 | POL1002      | Priya         |       18000.00 |           1 |               18000.00 |
|       103 | POL1003      | Kavin         |       15000.00 |           1 |               15000.00 |
|       104 | POL1004      | Divya         |       20000.00 |           1 |               20000.00 |
|       105 | POL1005      | Rahul         |        8000.00 |           0 |                7200.00 |
|       106 | POL1006      | Arun          |       14000.00 |           0 |               12600.00 |
+-----------+--------------+---------------+----------------+-------------+------------------------+
6 rows in set
*/
