
-- =====================================================
-- SET 1: LOGISTICS SHIPMENT ANALYSIS
-- File Name: advanced_reports.sql
-- =====================================================


-- DATABASE CREATION

DROP DATABASE IF EXISTS logistics_management;
CREATE DATABASE logistics_management;
USE logistics_management;


-- =====================================================
-- TABLE CREATION
-- =====================================================

-- 1. HUBS TABLE

CREATE TABLE hubs (
    hub_id INT PRIMARY KEY,
    hub_name VARCHAR(100) NOT NULL,
    city VARCHAR(50) NOT NULL
);


-- 2. CARRIERS TABLE

CREATE TABLE carriers (
    carrier_id INT PRIMARY KEY,
    carrier_name VARCHAR(100) NOT NULL
);


-- 3. CUSTOMERS TABLE

CREATE TABLE customers (
    customer_id INT PRIMARY KEY,
    customer_name VARCHAR(100) NOT NULL,
    city VARCHAR(50)
);


-- 4. EMPLOYEES TABLE

CREATE TABLE employees (
    employee_id INT PRIMARY KEY,
    employee_name VARCHAR(100) NOT NULL,
    supervisor_id INT,
    FOREIGN KEY (supervisor_id)
        REFERENCES employees(employee_id)
);


-- 5. SHIPMENTS TABLE

CREATE TABLE shipments (
    shipment_id INT PRIMARY KEY,
    tracking_number VARCHAR(30) UNIQUE NOT NULL,
    customer_id INT,
    carrier_id INT,
    origin_hub_id INT,
    destination_hub_id INT,
    ship_date DATE,
    expected_delivery DATE,
    actual_delivery DATE,
    shipping_cost DECIMAL(10,2),
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    FOREIGN KEY (carrier_id) REFERENCES carriers(carrier_id),
    FOREIGN KEY (origin_hub_id) REFERENCES hubs(hub_id),
    FOREIGN KEY (destination_hub_id) REFERENCES hubs(hub_id)
);


-- 6. DELIVERY EVENTS TABLE

CREATE TABLE delivery_events (
    event_id INT PRIMARY KEY,
    shipment_id INT,
    hub_id INT,
    event_date DATE,
    event_status VARCHAR(50),
    FOREIGN KEY (shipment_id) REFERENCES shipments(shipment_id),
    FOREIGN KEY (hub_id) REFERENCES hubs(hub_id)
);


-- =====================================================
-- INSERT SAMPLE DATA
-- =====================================================


-- HUBS

INSERT INTO hubs VALUES
(1, 'Chennai Hub', 'Chennai'),
(2, 'Madurai Hub', 'Madurai'),
(3, 'Trichy Hub', 'Trichy'),
(4, 'Coimbatore Hub', 'Coimbatore');


-- CARRIERS

INSERT INTO carriers VALUES
(1, 'FastTrack'),
(2, 'BlueDart'),
(3, 'SpeedX');


-- CUSTOMERS

INSERT INTO customers VALUES
(1, 'Arun', 'Chennai'),
(2, 'Priya', 'Madurai'),
(3, 'Kavin', 'Salem'),
(4, 'Divya', 'Trichy');


-- EMPLOYEES

INSERT INTO employees VALUES
(1, 'Meena', NULL),
(2, 'Ravi', 1),
(3, 'Kumar', 1),
(4, 'Anitha', 2);


-- SHIPMENTS

INSERT INTO shipments VALUES
(101, 'TRK1001', 1, 1, 1, 2, '2026-11-01', '2026-11-05', '2026-11-08', 500.00),
(102, 'TRK1002', 1, 2, 1, 3, '2026-11-05', '2026-11-10', '2026-11-11', 700.00),
(103, 'TRK1003', 1, 1, 2, 4, '2026-11-08', '2026-11-12', '2026-11-16', 900.00),
(104, 'TRK1004', 1, 3, 3, 1, '2026-11-10', '2026-11-15', '2026-11-15', 400.00),
(105, 'TRK1005', 2, 2, 2, 1, '2026-11-12', '2026-11-18', '2026-11-22', 600.00),
(106, 'TRK1006', 2, 1, 1, 4, '2026-11-15', '2026-11-20', '2026-11-23', 800.00),
(107, 'TRK1007', 3, 3, 3, 2, '2026-11-18', '2026-11-22', '2026-11-24', 300.00),
(108, 'TRK1008', 4, 2, 3, 4, '2026-11-20', '2026-11-25', NULL, 1000.00),
(109, 'TRK1009', 3, 1, 2, 3, '2026-11-22', '2026-11-27', '2026-12-01', 550.00),
(110, 'TRK1010', 4, 3, 1, 1, '2026-11-25', '2026-11-30', '2026-12-03', 650.00);


-- DELIVERY EVENTS

INSERT INTO delivery_events VALUES
(1, 101, 1, '2026-11-01', 'Shipment Booked'),
(2, 101, 2, '2026-11-08', 'Delivered'),
(3, 102, 1, '2026-11-05', 'Shipment Booked'),
(4, 102, 3, '2026-11-11', 'Delivered'),
(5, 103, 2, '2026-11-08', 'Shipment Booked'),
(6, 103, 4, '2026-11-16', 'Delivered'),
(7, 104, 3, '2026-11-10', 'Shipment Booked'),
(8, 104, 1, '2026-11-15', 'Delivered'),
(9, 105, 2, '2026-11-12', 'Shipment Booked'),
(10, 105, 1, '2026-11-22', 'Delivered'),
(11, 106, 1, '2026-11-15', 'Shipment Booked'),
(12, 106, 4, '2026-11-23', 'Delivered'),
(13, 107, 3, '2026-11-18', 'Shipment Booked'),
(14, 107, 2, '2026-11-24', 'Delivered'),
(15, 109, 2, '2026-11-22', 'Shipment Booked'),
(16, 109, 3, '2026-12-01', 'Delivered');


-- =====================================================
-- TASK 1: TEN BUSINESS QUESTIONS USING JOINS
-- =====================================================


-- QUERY 1: SHIPMENTS DELAYED BY MORE THAN TWO DAYS

SELECT
    s.shipment_id,
    s.tracking_number,
    c.carrier_name,
    s.expected_delivery,
    s.actual_delivery,
    DATEDIFF(s.actual_delivery, s.expected_delivery) AS delay_days
FROM shipments s
INNER JOIN carriers c
    ON s.carrier_id = c.carrier_id
WHERE s.actual_delivery IS NOT NULL
AND DATEDIFF(s.actual_delivery, s.expected_delivery) > 2;


-- QUERY 2: HUBS WITH NO OUTBOUND SHIPMENTS

SELECT
    h.hub_id,
    h.hub_name
FROM hubs h
LEFT JOIN shipments s
    ON h.hub_id = s.origin_hub_id
WHERE s.shipment_id IS NULL;


-- QUERY 3: EMPLOYEES WITH THEIR SUPERVISORS

SELECT
    e.employee_name AS employee,
    sup.employee_name AS supervisor
FROM employees e
LEFT JOIN employees sup
    ON e.supervisor_id = sup.employee_id;


-- QUERY 4: SHIPMENT DETAILS WITH CUSTOMER AND CARRIER

SELECT
    s.shipment_id,
    s.tracking_number,
    cu.customer_name,
    ca.carrier_name,
    s.shipping_cost
FROM shipments s
INNER JOIN customers cu
    ON s.customer_id = cu.customer_id
INNER JOIN carriers ca
    ON s.carrier_id = ca.carrier_id;


-- QUERY 5: ALL CUSTOMERS AND THEIR SHIPMENT DETAILS

SELECT
    cu.customer_id,
    cu.customer_name,
    s.tracking_number
FROM customers cu
LEFT JOIN shipments s
    ON cu.customer_id = s.customer_id;


-- QUERY 6: ALL HUBS AND THEIR OUTBOUND SHIPMENT DETAILS

SELECT
    h.hub_name,
    s.tracking_number,
    s.shipping_cost
FROM shipments s
RIGHT JOIN hubs h
    ON s.origin_hub_id = h.hub_id;


-- QUERY 7: SHIPMENTS WITHOUT DELIVERY EVENTS

SELECT
    s.shipment_id,
    s.tracking_number
FROM shipments s
LEFT JOIN delivery_events de
    ON s.shipment_id = de.shipment_id
WHERE de.event_id IS NULL;


-- QUERY 8: SHIPMENT ROUTE DETAILS

SELECT
    s.tracking_number,
    origin.hub_name AS origin_hub,
    destination.hub_name AS destination_hub
FROM shipments s
INNER JOIN hubs origin
    ON s.origin_hub_id = origin.hub_id
INNER JOIN hubs destination
    ON s.destination_hub_id = destination.hub_id;


-- QUERY 9: CARRIER-WISE SHIPMENT COUNT


SELECT
    c.carrier_name,
    COUNT(s.shipment_id) AS total_shipments
FROM carriers c
LEFT JOIN shipments s
    ON c.carrier_id = s.carrier_id
GROUP BY c.carrier_id, c.carrier_name;


-- QUERY 10: DELIVERY EVENTS WITH HUB DETAILS

SELECT
    s.tracking_number,
    h.hub_name,
    de.event_status,
    de.event_date
FROM delivery_events de
INNER JOIN shipments s
    ON de.shipment_id = s.shipment_id
INNER JOIN hubs h
    ON de.hub_id = h.hub_id;


-- =====================================================
-- TASK 2: IN, EXISTS, ANY AND ALL
-- =====================================================


-- QUERY 11: CUSTOMERS WHO SHIPPED TO EVERY 

SELECT
    cu.customer_id,
    cu.customer_name
FROM customers cu
WHERE NOT EXISTS (
    SELECT 1
    FROM hubs h
    WHERE h.hub_id NOT IN (
        SELECT s.destination_hub_id
        FROM shipments s
        WHERE s.customer_id = cu.customer_id
    )
);


-- QUERY 12: CUSTOMERS WHO HAVE AT LEAST ONE SHIPMENT

SELECT
    cu.customer_id,
    cu.customer_name
FROM customers cu
WHERE EXISTS (
    SELECT 1
    FROM shipments s
    WHERE s.customer_id = cu.customer_id
);


-- QUERY 13: CARRIERS WHOSE AVERAGE DELAY IS ABOVE

SELECT
    c.carrier_name,
    ROUND(AVG(DATEDIFF(s.actual_delivery, s.expected_delivery)), 2)
        AS average_delay
FROM carriers c
INNER JOIN shipments s
    ON c.carrier_id = s.carrier_id
WHERE s.actual_delivery IS NOT NULL
GROUP BY c.carrier_id, c.carrier_name
HAVING AVG(DATEDIFF(s.actual_delivery, s.expected_delivery)) >
ALL (
    SELECT AVG(DATEDIFF(actual_delivery, expected_delivery))
    FROM shipments
    WHERE actual_delivery IS NOT NULL
);


-- QUERY 14: SHIPMENTS WITH COST GREATER THAN ANY


SELECT
    tracking_number,
    shipping_cost
FROM shipments
WHERE shipping_cost > ANY (
    SELECT s.shipping_cost
    FROM shipments s
    INNER JOIN carriers c
        ON s.carrier_id = c.carrier_id
    WHERE c.carrier_name = 'SpeedX'
);


-- =====================================================
-- TASK 3: REWRITE TWO SUBQUERIES AS JOINS
-- =====================================================


-- QUERY 15: SUBQUERY VERSION


SELECT
    customer_id,
    customer_name
FROM customers
WHERE customer_id IN (
    SELECT customer_id
    FROM shipments
);


-- QUERY 16: JOIN VERSION OF QUERY 15

SELECT DISTINCT
    cu.customer_id,
    cu.customer_name
FROM customers cu
INNER JOIN shipments s
    ON cu.customer_id = s.customer_id;


-- QUERY 17: SUBQUERY VERSION

SELECT
    carrier_id,
    carrier_name
FROM carriers
WHERE carrier_id IN (
    SELECT carrier_id
    FROM shipments
    WHERE shipping_cost > 600
);


-- QUERY 18: JOIN VERSION OF QUERY 17

SELECT DISTINCT
    c.carrier_id,
    c.carrier_name
FROM carriers c
INNER JOIN shipments s
    ON c.carrier_id = s.carrier_id
WHERE s.shipping_cost > 600;


-- =====================================================
-- TASK 4: SECOND-HIGHEST SHIPPING COST PER HUB
-- =====================================================


-- QUERY 19: NESTED SUBQUERY

SELECT
    h.hub_name,
    (
        SELECT MAX(s1.shipping_cost)
        FROM shipments s1
        WHERE s1.origin_hub_id = h.hub_id
        AND s1.shipping_cost < (
            SELECT MAX(s2.shipping_cost)
            FROM shipments s2
            WHERE s2.origin_hub_id = h.hub_id
        )
    ) AS second_highest_shipping_cost
FROM hubs h
WHERE EXISTS (
    SELECT 1
    FROM shipments s
    WHERE s.origin_hub_id = h.hub_id
);


-- =====================================================
-- TASK 5: JOIN CHOICE EXPLANATION
-- =====================================================

-- QUERY 1: INNER JOIN
-- Only shipments with matching carrier information are required.

-- QUERY 2: LEFT JOIN
-- All hubs must be considered, including hubs without shipments.

-- QUERY 3: SELF JOIN
-- Employees and supervisors are stored in the same table.

-- QUERY 4: INNER JOIN
-- Only matching shipment, customer and carrier records are required.

-- QUERY 5: LEFT JOIN
-- All customers must be displayed, including customers without shipments.

-- QUERY 6: RIGHT JOIN
-- All hubs must be displayed, including hubs without outbound shipments.

-- QUERY 7: LEFT JOIN
-- Shipments without matching delivery events must be identified.

-- QUERY 8: INNER JOIN
-- Shipment records must have matching origin and destination hubs.

-- QUERY 9: LEFT JOIN
-- All carriers must be displayed, including carriers without shipments.

-- QUERY 10: INNER JOIN
-- Only delivery events with matching shipment and hub records are required.


-- =====================================================
-- DISPLAY TABLE DATA
-- =====================================================

SELECT * FROM hubs;
SELECT * FROM carriers;
SELECT * FROM customers;
SELECT * FROM employees;
SELECT * FROM shipments;
SELECT * FROM delivery_events;


