USE hospital_management_sys;

INSERT INTO Patient
(patient_id, patient_name, address)
VALUES
(1, 'Arun', 'Madurai'),
(2, 'Priya', 'Chennai'),
(3, 'Kavin', 'Salem'),
(4, 'Divya', 'Trichy');

INSERT INTO Department
(department_id, department_name)
VALUES
(1, 'Cardiology'),
(2, 'Dermatology'),
(3, 'Neurology');

INSERT INTO Doctor
(doctor_id, doctor_name, department_id)
VALUES
(1, 'Dr. Kumar', 1),
(2, 'Dr. Meena', 2),
(3, 'Dr. Ravi', 3);

INSERT INTO Visit
(visit_id, patient_id, doctor_id,
 visit_date, diagnosis, prescription)
VALUES
(1, 1, 1, '2026-11-05', 'Hypertension', 'Amlodipine'),
(2, 2, 2, '2026-11-08', 'Allergy', 'Cetirizine'),
(3, 3, 3, '2026-12-02', 'Migraine', 'Paracetamol'),
(4, 4, 1, '2026-12-10', 'Chest pain', 'Aspirin'),
(5, 1, 2, '2026-12-15', 'Skin infection', 'Cream');

INSERT INTO Billing
(bill_id, visit_id, bill_amount, status)
VALUES
(1, 1, 2500.00, 'PAID'),
(2, 2, 1500.00, 'PAID'),
(3, 3, 2000.00, 'OPEN'),
(4, 4, 3500.00, 'OPEN'),
(5, 5, 1800.00, 'OPEN');