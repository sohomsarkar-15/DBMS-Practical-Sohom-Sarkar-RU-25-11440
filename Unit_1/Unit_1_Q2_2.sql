
/*
Name: Sohom Sarkar
Roll Number: RU-25-11440
Unit Number: 1
Question Number: 1.2
Practical Title: Relational Database Design for a Clinic
Database: MySQL 8.0

OBJECTIVE:
To design a clinic database for managing patients,
doctors, appointments, prescriptions and billing.
*/

-- ==========================================
-- PART 1: CREATE TABLES
-- ==========================================
create database if not EXISTS ClinicDB;
use ClinicDB;
CREATE TABLE Patient (
    patient_id INT PRIMARY KEY,
    patient_name VARCHAR(100) NOT NULL,
    age INT CHECK (age > 0),
    gender VARCHAR(10),
    phone VARCHAR(15) UNIQUE,
    address VARCHAR(200)
);

CREATE TABLE Doctor (
    doctor_id INT PRIMARY KEY,
    doctor_name VARCHAR(100) NOT NULL,
    specialization VARCHAR(100),
    phone VARCHAR(15) UNIQUE,
    consultation_fee NUMERIC(10,2) CHECK (consultation_fee >= 0)
);

CREATE TABLE Appointment (
    appointment_id INT PRIMARY KEY,
    patient_id INT NOT NULL REFERENCES Patient(patient_id),
    doctor_id INT NOT NULL REFERENCES Doctor(doctor_id),
    appointment_date DATE NOT NULL,
    appointment_time TIME NOT NULL,
    status VARCHAR(20) DEFAULT 'Scheduled'
        CHECK (status IN ('Scheduled', 'Completed', 'Cancelled'))
);

CREATE TABLE Prescription (
    prescription_id INT PRIMARY KEY,
    appointment_id INT NOT NULL REFERENCES Appointment(appointment_id),
    medicine_name VARCHAR(100) NOT NULL,
    dosage VARCHAR(50),
    duration_days INT CHECK (duration_days > 0)
);

CREATE TABLE Billing (
    bill_id INT PRIMARY KEY,
    appointment_id INT NOT NULL UNIQUE
        REFERENCES Appointment(appointment_id),
    bill_date DATE NOT NULL,
    consultation_charge NUMERIC(10,2) CHECK (consultation_charge >= 0),
    medicine_charge NUMERIC(10,2) DEFAULT 0
        CHECK (medicine_charge >= 0),
    total_amount NUMERIC(10,2) NOT NULL
        CHECK (total_amount >= 0),
    payment_status VARCHAR(20)
        CHECK (payment_status IN ('Paid', 'Pending'))
);

-- ==========================================
-- PART 2: INSERT SAMPLE DATA
-- ==========================================

INSERT INTO Patient VALUES
(1, 'Aman Sharma', 21, 'Male', '9876543210', 'Raipur'),
(2, 'Riya Verma', 22, 'Female', '9876543211', 'Durg'),
(3, 'Rahul Singh', 25, 'Male', '9876543212', 'Bhilai');

INSERT INTO Doctor VALUES
(101, 'Dr. Amit Kumar', 'Cardiology', '9000000001', 500.00),
(102, 'Dr. Neha Sharma', 'Dermatology', '9000000002', 400.00),
(103, 'Dr. Raj Patel', 'General Physician', '9000000003', 300.00);

INSERT INTO Appointment VALUES
(1001, 1, 101, '2026-12-20', '10:00:00', 'Completed'),
(1002, 2, 102, '2026-12-20', '11:00:00', 'Completed'),
(1003, 3, 103, '2026-12-21', '12:00:00', 'Scheduled');

INSERT INTO Prescription VALUES
(501, 1001, 'Aspirin', '1 tablet daily', 5),
(502, 1001, 'Atorvastatin', '1 tablet at night', 10),
(503, 1002, 'Cetirizine', '1 tablet daily', 3);

INSERT INTO Billing VALUES
(701, 1001, '2026-12-20', 500.00, 200.00, 700.00, 'Paid'),
(702, 1002, '2026-12-20', 400.00, 100.00, 500.00, 'Pending');

-- ==========================================
-- PART 3: DISPLAY ALL TABLES
-- ==========================================

SELECT * FROM Patient;
SELECT * FROM Doctor;
SELECT * FROM Appointment;
SELECT * FROM Prescription;
SELECT * FROM Billing;

-- ==========================================
-- PART 4: CLINIC APPOINTMENT DETAILS
-- ==========================================

SELECT
    a.appointment_id,
    p.patient_name,
    d.doctor_name,
    d.specialization,
    a.appointment_date,
    a.appointment_time,
    a.status
FROM Appointment a
JOIN Patient p ON a.patient_id = p.patient_id
JOIN Doctor d ON a.doctor_id = d.doctor_id;

-- ==========================================
-- PART 5: PRESCRIPTION DETAILS
-- ==========================================

SELECT
    p.patient_name,
    pr.medicine_name,
    pr.dosage,
    pr.duration_days
FROM Prescription pr
JOIN Appointment a
    ON pr.appointment_id = a.appointment_id
JOIN Patient p
    ON a.patient_id = p.patient_id;

-- ==========================================
-- PART 6: BILLING DETAILS
-- ==========================================

SELECT
    p.patient_name,
    b.bill_id,
    b.total_amount,
    b.payment_status
FROM Billing b
JOIN Appointment a
    ON b.appointment_id = a.appointment_id
JOIN Patient p
    ON a.patient_id = p.patient_id;

-- ==========================================
-- PART 7: SCHEMA AND INSTANCE
-- ==========================================

-- Schema means the structure of database.
-- Example: Patient table with its columns and data types.

-- Instance means actual records stored in database.
-- Example: Aman Sharma, age 21, Raipur.

SELECT
    column_name,
    data_type
FROM information_schema.columns
WHERE table_name = 'patient'
ORDER BY ordinal_position;

-- Sample database instance
SELECT * FROM Patient;

-- ==========================================
-- PART 8: SUMMARY
-- ==========================================

SELECT COUNT(*) AS total_patients FROM Patient;

SELECT COUNT(*) AS total_doctors FROM Doctor;

SELECT COUNT(*) AS total_appointments FROM Appointment;

SELECT COUNT(*) AS total_prescriptions FROM Prescription;

SELECT COUNT(*) AS total_bills FROM Billing;
