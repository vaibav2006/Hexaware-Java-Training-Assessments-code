CREATE DATABASE hospital_management;
USE hospital_management;

CREATE TABLE Patient (
    patient_id INT AUTO_INCREMENT PRIMARY KEY,
    patient_name VARCHAR(100) NOT NULL,
    address VARCHAR(150) NOT NULL
) ENGINE=InnoDB;

CREATE TABLE Department (
    department_id INT AUTO_INCREMENT PRIMARY KEY,
    department_name VARCHAR(100) NOT NULL UNIQUE
) ENGINE=InnoDB;

CREATE TABLE Doctor (
    doctor_id INT AUTO_INCREMENT PRIMARY KEY,
    doctor_name VARCHAR(100) NOT NULL,
    department_id INT NOT NULL,
    FOREIGN KEY (department_id)
        REFERENCES Department(department_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE Visit (
    visit_id INT AUTO_INCREMENT PRIMARY KEY,
    patient_id INT NOT NULL,
    doctor_id INT NOT NULL,
    visit_date DATE NOT NULL,
    diagnosis VARCHAR(150) NOT NULL,
    prescription VARCHAR(200),
    CHECK (visit_date >= '1900-01-01'),
    FOREIGN KEY (patient_id)
        REFERENCES Patient(patient_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    FOREIGN KEY (doctor_id)
        REFERENCES Doctor(doctor_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE Billing (
    bill_id INT AUTO_INCREMENT PRIMARY KEY,
    visit_id INT NOT NULL UNIQUE,
    bill_amount DECIMAL(10,2) NOT NULL,
    status VARCHAR(10) NOT NULL DEFAULT 'OPEN',
    CHECK (bill_amount >= 0),
    CHECK (status IN ('OPEN','PAID','CLOSED')),
    FOREIGN KEY (visit_id)
        REFERENCES Visit(visit_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
) ENGINE=InnoDB;

-- Testing invalid records
-- Negative bill amount:
INSERT INTO Billing (visit_id, bill_amount)
VALUES (1, -500);
-- Error Code: 3819. Check constraint 'billing_chk_1' is violated.

-- Default status:
INSERT INTO Billing (visit_id, bill_amount)
VALUES (6, 2500);
-- Error Code: 1452. Cannot add or update a child row: a foreign key constraint fails (`hospital_management`.`billing`, CONSTRAINT `billing_ibfk_1` FOREIGN KEY (`visit_id`) REFERENCES `visit` (`visit_id`) ON DELETE RESTRICT ON UPDATE CASCADE)

-- Invalid date:
INSERT INTO Visit
(patient_id, doctor_id, visit_date, diagnosis)
VALUES (1, 1, '2026-02-30', 'Fever');
-- Error Code: 1064. You have an error in your SQL syntax; check the manual that corresponds to your MySQL server version for the right syntax to use near 'patient_id, doctor_id, visit_date, diagnosis) VALUES (1, 1, '2026-02-30', 'Fever' at line 1
