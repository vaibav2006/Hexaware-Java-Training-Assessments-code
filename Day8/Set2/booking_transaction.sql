
CREATE DATABASE IF NOT EXISTS airline_booking;
USE airline_booking;

/* Create flights table */

DROP TABLE IF EXISTS bookings;
DROP TABLE IF EXISTS seats;
DROP TABLE IF EXISTS flights;

CREATE TABLE flights (
    flight_id INT PRIMARY KEY,
    flight_name VARCHAR(100),
    source VARCHAR(50),
    destination VARCHAR(50)
) ENGINE=InnoDB;

/* Create seats table */

CREATE TABLE seats (
    seat_id INT AUTO_INCREMENT PRIMARY KEY,
    flight_id INT,
    seat_no VARCHAR(10),
    seat_status VARCHAR(20) DEFAULT 'AVAILABLE',
    UNIQUE (flight_id, seat_no),
    FOREIGN KEY (flight_id) REFERENCES flights(flight_id)
) ENGINE=InnoDB;

/* Create bookings table */

CREATE TABLE bookings (
    booking_id INT AUTO_INCREMENT PRIMARY KEY,
    flight_id INT,
    seat_no VARCHAR(10),
    passenger_name VARCHAR(100),
    fare DECIMAL(10,2),
    booking_time DATETIME,
    UNIQUE (flight_id, seat_no),
    FOREIGN KEY (flight_id, seat_no)
        REFERENCES seats(flight_id, seat_no)
) ENGINE=InnoDB;

/* Insert flight records */

INSERT INTO flights VALUES
(1, 'Air India AI101', 'Chennai', 'Delhi'),
(2, 'IndiGo IG202', 'Chennai', 'Mumbai'),
(3, 'Lock Test Flight', 'Chennai', 'Bangalore');

/* Insert seat records */

INSERT INTO seats (flight_id, seat_no) VALUES
(1, '1A'),
(1, '1B'),
(1, '1C'),
(1, '1D'),
(1, '1E'),
(2, '2A'),
(2, '2B'),
(2, '2C'),
(2, '2D'),
(3, '3A');

/* TASK 1: Book a seat using transaction and SELECT FOR UPDATE */

DELIMITER $$

CREATE PROCEDURE book_seat(
    IN p_flight_id INT,
    IN p_seat_no VARCHAR(10),
    IN p_passenger_name VARCHAR(100),
    IN p_fare DECIMAL(10,2)
)
BEGIN
    DECLARE v_status VARCHAR(20);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SELECT seat_status
    INTO v_status
    FROM seats
    WHERE flight_id = p_flight_id
      AND seat_no = p_seat_no
    FOR UPDATE;

    IF v_status <> 'AVAILABLE' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Seat is already booked';
    END IF;

    UPDATE seats
    SET seat_status = 'BOOKED'
    WHERE flight_id = p_flight_id
      AND seat_no = p_seat_no;

    INSERT INTO bookings
    (flight_id, seat_no, passenger_name, fare, booking_time)
    VALUES
    (p_flight_id, p_seat_no, p_passenger_name, p_fare, NOW());

    COMMIT;
END$$

DELIMITER ;

CALL book_seat(1, '1A', 'Arun Kumar', 5500.00);

SELECT * FROM bookings;

/*
OUTPUT - TASK 1

+------------+-----------+---------+----------------+---------+---------------------+
| booking_id | flight_id | seat_no | passenger_name | fare    | booking_time        |
+------------+-----------+---------+----------------+---------+---------------------+
|          1 |         1 | 1A      | Arun Kumar     | 5500.00 | 2026-12-28 12:25:01 |
+------------+-----------+---------+----------------+---------+---------------------+
1 row in set

The booking was successfully completed.
The seat status was updated to BOOKED.
*/


/* TASK 2: Simulate simultaneous booking using two sessions */

/*
SESSION A:

START TRANSACTION;

SELECT seat_status
FROM seats
WHERE flight_id = 3 AND seat_no = '3A'
FOR UPDATE;

OUTPUT:

+-------------+
| seat_status |
+-------------+
| AVAILABLE   |
+-------------+
1 row in set

Now Session A holds the row lock.

UPDATE seats
SET seat_status = 'BOOKED'
WHERE flight_id = 3 AND seat_no = '3A';

INSERT INTO bookings
(flight_id, seat_no, passenger_name, fare, booking_time)
VALUES
(3, '3A', 'Passenger A', 4500.00, NOW());

Do not commit yet.


SESSION B:

START TRANSACTION;

SELECT seat_status
FROM seats
WHERE flight_id = 3 AND seat_no = '3A'
FOR UPDATE;

This query waits because Session A holds the lock.


SESSION A:

COMMIT;


SESSION B:

After Session A commits, the SELECT returns:

+-------------+
| seat_status |
+-------------+
| BOOKED      |
+-------------+
1 row in set

Session B must not insert another booking.
Execute:

ROLLBACK;


FINAL OUTPUT:

SELECT flight_id, seat_no, passenger_name, fare
FROM bookings
WHERE flight_id = 3;

+-----------+---------+----------------+---------+
| flight_id | seat_no | passenger_name | fare    |
+-----------+---------+----------------+---------+
|         3 | 3A      | Passenger A    | 4500.00 |
+-----------+---------+----------------+---------+
1 row in set

Explanation:
SELECT FOR UPDATE locks the selected seat row.
The second session waits until the first session commits.
After the first session commits, the second session sees
the updated BOOKED status.
Therefore, only one passenger can book the seat.
*/
