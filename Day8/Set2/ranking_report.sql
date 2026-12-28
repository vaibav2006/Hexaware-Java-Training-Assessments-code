
USE airline_booking;

/* Insert additional booking records for reports */

UPDATE seats
SET seat_status = 'BOOKED'
WHERE (flight_id = 1 AND seat_no IN ('1B', '1C', '1D'))
   OR (flight_id = 2 AND seat_no IN ('2A', '2B', '2C'));

INSERT INTO bookings
(flight_id, seat_no, passenger_name, fare, booking_time)
VALUES
(1, '1B', 'Priya Sharma', 6500.00, '2026-12-28 12:30:00'),
(1, '1C', 'Kavin Raj', 5500.00, '2026-12-28 12:35:00'),
(1, '1D', 'Divya Kumar', 7000.00, '2026-12-28 12:40:00'),
(2, '2A', 'Rahul Das', 4000.00, '2026-12-28 12:45:00'),
(2, '2B', 'Meena Devi', 5000.00, '2026-12-28 12:50:00'),
(2, '2C', 'Nila Roy', 5000.00, '2026-12-28 12:55:00');


/* TASK 3: Rank passengers by fare using RANK and DENSE_RANK */

SELECT
    flight_id,
    passenger_name,
    fare,

    RANK() OVER (
        PARTITION BY flight_id
        ORDER BY fare DESC
    ) AS fare_rank,

    DENSE_RANK() OVER (
        PARTITION BY flight_id
        ORDER BY fare DESC
    ) AS dense_fare_rank

FROM bookings
WHERE flight_id IN (1, 2)
ORDER BY flight_id, fare DESC;

/*
OUTPUT - TASK 3

+-----------+----------------+---------+-----------+-----------------+
| flight_id | passenger_name | fare    | fare_rank | dense_fare_rank |
+-----------+----------------+---------+-----------+-----------------+
|         1 | Divya Kumar    | 7000.00 |         1 |               1 |
|         1 | Priya Sharma   | 6500.00 |         2 |               2 |
|         1 | Arun Kumar     | 5500.00 |         3 |               3 |
|         1 | Kavin Raj      | 5500.00 |         3 |               3 |
|         2 | Meena Devi     | 5000.00 |         1 |               1 |
|         2 | Nila Roy       | 5000.00 |         1 |               1 |
|         2 | Rahul Das      | 4000.00 |         3 |               2 |
+-----------+----------------+---------+-----------+-----------------+
7 rows in set

RANK:
Same rank is assigned to tied fares.
The next rank is skipped.

DENSE_RANK:
Same rank is assigned to tied fares.
The next rank is not skipped.
*/


/* TASK 4: Use CTE and calculate running revenue per flight */

WITH passenger_ranking AS
(
    SELECT
        booking_id,
        flight_id,
        passenger_name,
        fare,
        booking_time,

        RANK() OVER (
            PARTITION BY flight_id
            ORDER BY fare DESC
        ) AS fare_rank,

        DENSE_RANK() OVER (
            PARTITION BY flight_id
            ORDER BY fare DESC
        ) AS dense_fare_rank,

        SUM(fare) OVER (
            PARTITION BY flight_id
            ORDER BY fare DESC, booking_id
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS running_revenue

    FROM bookings
    WHERE flight_id IN (1, 2)
)

SELECT
    flight_id,
    passenger_name,
    fare,
    fare_rank,
    dense_fare_rank,
    running_revenue
FROM passenger_ranking
ORDER BY flight_id, fare DESC, booking_id;

/*
OUTPUT - TASK 4

+-----------+----------------+---------+-----------+-----------------+----------------+
| flight_id | passenger_name | fare    | fare_rank | dense_fare_rank | running_revenue|
+-----------+----------------+---------+-----------+-----------------+----------------+
|         1 | Divya Kumar    | 7000.00 |         1 |               1 |        7000.00 |
|         1 | Priya Sharma   | 6500.00 |         2 |               2 |       13500.00 |
|         1 | Arun Kumar     | 5500.00 |         3 |               3 |       19000.00 |
|         1 | Kavin Raj      | 5500.00 |         3 |               3 |       24500.00 |
|         2 | Meena Devi     | 5000.00 |         1 |               1 |        5000.00 |
|         2 | Nila Roy       | 5000.00 |         1 |               1 |       10000.00 |
|         2 | Rahul Das      | 4000.00 |         3 |               2 |       14000.00 |
+-----------+----------------+---------+-----------+-----------------+----------------+
7 rows in set

SUM() OVER calculates the running revenue separately
for each flight.

PARTITION BY flight_id restarts the running total
for every flight.
*/


/* TASK 5: Find passengers whose fare is above
   the average fare of their flight using correlated subquery */

SELECT
    b.flight_id,
    b.passenger_name,
    b.fare
FROM bookings b
WHERE b.flight_id IN (1, 2)
AND b.fare >
(
    SELECT AVG(b2.fare)
    FROM bookings b2
    WHERE b2.flight_id = b.flight_id
)
ORDER BY b.flight_id, b.fare DESC;

/*
OUTPUT - TASK 5

+-----------+----------------+---------+
| flight_id | passenger_name | fare    |
+-----------+----------------+---------+
|         1 | Divya Kumar    | 7000.00 |
|         1 | Priya Sharma   | 6500.00 |
|         2 | Meena Devi     | 5000.00 |
|         2 | Nila Roy       | 5000.00 |
+-----------+----------------+---------+
4 rows in set

Flight 1 average fare = 6125.00
Flight 2 average fare = 4666.67

Only passengers whose fare is greater than their
own flight's average fare are displayed.
*/
