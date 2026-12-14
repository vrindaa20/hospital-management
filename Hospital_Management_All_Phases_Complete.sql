/*
===============================================================================
DATABASE MANAGEMENT SYSTEMS PROJECT
Hospital Patient & Appointment Management System
Student: Vrinda Sharma | Roll No.: 2510993524 | Section: G-15
MySQL 8.0+

PHASE 1: Case study and requirements (documentation only; no SQL)
PHASE 2: ER model, relationships, FDs and normalization (design work)
PHASE 3: Relational schema, table creation, constraints, sample data, view,
         joins and verification.
PHASE 4: Cursors, stored procedures, functions, triggers and demonstrations.

EXECUTION:
Run this complete file in MySQL Workbench using MySQL 8.0+.
WARNING: The Phase 3 section DROPS and recreates the project tables.
It will erase existing rows in these project tables before inserting sample data.
Use a test/development database, not a database containing data you need.
===============================================================================
*/

-- ============================================================================
-- PHASE 3: DATABASE AND TABLE IMPLEMENTATION
-- ============================================================================

CREATE DATABASE IF NOT EXISTS Hospital_Management;
USE Hospital_Management;

-- Drop child tables first so the script can be rerun.
DROP VIEW IF EXISTS Bill_Total_View;
DROP TABLE IF EXISTS Prescription_Medicine;
DROP TABLE IF EXISTS Test_Record;
DROP TABLE IF EXISTS Bill;
DROP TABLE IF EXISTS Appointment;
DROP TABLE IF EXISTS Admission;
DROP TABLE IF EXISTS Patient_Phone;
DROP TABLE IF EXISTS Prescription;
DROP TABLE IF EXISTS Diagnostic_Test;
DROP TABLE IF EXISTS Medicine;
DROP TABLE IF EXISTS Room;
DROP TABLE IF EXISTS Doctor;
DROP TABLE IF EXISTS Patient;
DROP TABLE IF EXISTS Department;

-- 1. Department
CREATE TABLE Department (
    Department_ID INT NOT NULL,
    Department_Name VARCHAR(100) NOT NULL,
    Location VARCHAR(100),
    Description VARCHAR(255),
    CONSTRAINT pk_department PRIMARY KEY (Department_ID),
    CONSTRAINT uq_department_name UNIQUE (Department_Name)
);

-- 2. Patient
CREATE TABLE Patient (
    Patient_ID INT NOT NULL,
    Name VARCHAR(100) NOT NULL,
    Date_of_Birth DATE,
    Gender VARCHAR(20),
    Phone VARCHAR(20),
    Email VARCHAR(100),
    Street VARCHAR(100),
    City VARCHAR(50),
    State VARCHAR(50),
    PIN VARCHAR(12),
    Blood_Group VARCHAR(5),
    Emergency_Contact VARCHAR(100),
    CONSTRAINT pk_patient PRIMARY KEY (Patient_ID),
    CONSTRAINT ck_patient_gender CHECK
      (Gender IS NULL OR Gender IN ('Female','Male','Other','Prefer not to say')),
    CONSTRAINT ck_patient_blood_group CHECK
      (Blood_Group IS NULL OR Blood_Group IN ('A+','A-','B+','B-','AB+','AB-','O+','O-'))
);

-- 3. Patient_Phone
CREATE TABLE Patient_Phone (
    Patient_ID INT NOT NULL,
    Phone VARCHAR(20) NOT NULL,
    CONSTRAINT pk_patient_phone PRIMARY KEY (Patient_ID, Phone),
    CONSTRAINT fk_patient_phone_patient FOREIGN KEY (Patient_ID)
      REFERENCES Patient(Patient_ID) ON UPDATE CASCADE ON DELETE RESTRICT
);

-- 4. Doctor
CREATE TABLE Doctor (
    Doctor_ID INT NOT NULL,
    Department_ID INT NOT NULL,
    Name VARCHAR(100) NOT NULL,
    Qualification VARCHAR(100),
    Specialisation VARCHAR(100),
    Phone VARCHAR(20),
    Email VARCHAR(100),
    Consultation_Fee DECIMAL(10,2) NOT NULL DEFAULT 0,
    Joining_Date DATE,
    Status VARCHAR(20) NOT NULL DEFAULT 'Active',
    CONSTRAINT pk_doctor PRIMARY KEY (Doctor_ID),
    CONSTRAINT fk_doctor_department FOREIGN KEY (Department_ID)
      REFERENCES Department(Department_ID) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT ck_doctor_fee CHECK (Consultation_Fee >= 0),
    CONSTRAINT ck_doctor_status CHECK (Status IN ('Active','On Leave','Inactive'))
);

-- 5. Appointment
CREATE TABLE Appointment (
    Appointment_ID INT NOT NULL,
    Patient_ID INT NOT NULL,
    Doctor_ID INT NOT NULL,
    Appointment_Date DATE NOT NULL,
    Appointment_Time TIME NOT NULL,
    Status VARCHAR(20) NOT NULL DEFAULT 'Scheduled',
    Reason VARCHAR(255),
    Created_Date DATE NOT NULL,
    Scheduled_Time TIME GENERATED ALWAYS AS
      (CASE WHEN Status = 'Scheduled' THEN Appointment_Time ELSE NULL END) STORED,
    CONSTRAINT pk_appointment PRIMARY KEY (Appointment_ID),
    CONSTRAINT fk_appointment_patient FOREIGN KEY (Patient_ID)
      REFERENCES Patient(Patient_ID) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_appointment_doctor FOREIGN KEY (Doctor_ID)
      REFERENCES Doctor(Doctor_ID) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT ck_appointment_status CHECK
      (Status IN ('Scheduled','Completed','Cancelled','No-Show')),
    CONSTRAINT uq_doctor_slot UNIQUE (Doctor_ID, Appointment_Date, Scheduled_Time)
);

-- 6. Room
CREATE TABLE Room (
    Room_ID INT NOT NULL,
    Room_Number VARCHAR(20) NOT NULL,
    Room_Type VARCHAR(50),
    Floor INT,
    Daily_Charge DECIMAL(10,2) NOT NULL DEFAULT 0,
    Status VARCHAR(20) NOT NULL DEFAULT 'Available',
    CONSTRAINT pk_room PRIMARY KEY (Room_ID),
    CONSTRAINT uq_room_number UNIQUE (Room_Number),
    CONSTRAINT ck_room_charge CHECK (Daily_Charge >= 0),
    CONSTRAINT ck_room_status CHECK (Status IN ('Available','Occupied','Maintenance'))
);

-- 7. Admission
CREATE TABLE Admission (
    Admission_ID INT NOT NULL,
    Patient_ID INT NOT NULL,
    Room_ID INT NOT NULL,
    Admission_Date DATE NOT NULL,
    Discharge_Date DATE,
    Admission_Type VARCHAR(50),
    Reason VARCHAR(255),
    Status VARCHAR(20) NOT NULL DEFAULT 'Admitted',
    CONSTRAINT pk_admission PRIMARY KEY (Admission_ID),
    CONSTRAINT fk_admission_patient FOREIGN KEY (Patient_ID)
      REFERENCES Patient(Patient_ID) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_admission_room FOREIGN KEY (Room_ID)
      REFERENCES Room(Room_ID) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT ck_admission_dates CHECK
      (Discharge_Date IS NULL OR Discharge_Date >= Admission_Date),
    CONSTRAINT ck_admission_status CHECK
      (Status IN ('Admitted','Discharged','Cancelled'))
);

-- 8. Prescription
CREATE TABLE Prescription (
    Prescription_ID INT NOT NULL,
    Patient_ID INT NOT NULL,
    Doctor_ID INT NOT NULL,
    Prescription_Date DATE NOT NULL,
    Instructions VARCHAR(255),
    Notes VARCHAR(255),
    CONSTRAINT pk_prescription PRIMARY KEY (Prescription_ID),
    CONSTRAINT fk_prescription_patient FOREIGN KEY (Patient_ID)
      REFERENCES Patient(Patient_ID) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_prescription_doctor FOREIGN KEY (Doctor_ID)
      REFERENCES Doctor(Doctor_ID) ON UPDATE CASCADE ON DELETE RESTRICT
);

-- 9. Medicine
CREATE TABLE Medicine (
    Medicine_ID INT NOT NULL,
    Medicine_Name VARCHAR(100) NOT NULL,
    Category VARCHAR(50),
    Unit_Price DECIMAL(10,2) NOT NULL DEFAULT 0,
    Stock_Quantity INT NOT NULL DEFAULT 0,
    Expiry_Date DATE,
    CONSTRAINT pk_medicine PRIMARY KEY (Medicine_ID),
    CONSTRAINT ck_medicine_price CHECK (Unit_Price >= 0),
    CONSTRAINT ck_medicine_stock CHECK (Stock_Quantity >= 0)
);

-- 10. Prescription_Medicine
CREATE TABLE Prescription_Medicine (
    Prescription_ID INT NOT NULL,
    Medicine_ID INT NOT NULL,
    Quantity INT NOT NULL,
    Dosage VARCHAR(100) NOT NULL,
    Frequency VARCHAR(100) NOT NULL,
    Duration VARCHAR(100),
    CONSTRAINT pk_prescription_medicine PRIMARY KEY (Prescription_ID, Medicine_ID),
    CONSTRAINT fk_pm_prescription FOREIGN KEY (Prescription_ID)
      REFERENCES Prescription(Prescription_ID) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_pm_medicine FOREIGN KEY (Medicine_ID)
      REFERENCES Medicine(Medicine_ID) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT ck_pm_quantity CHECK (Quantity > 0)
);

-- 11. Diagnostic_Test
CREATE TABLE Diagnostic_Test (
    Test_ID INT NOT NULL,
    Department_ID INT NOT NULL,
    Test_Name VARCHAR(100) NOT NULL,
    Test_Type VARCHAR(50),
    Cost DECIMAL(10,2) NOT NULL DEFAULT 0,
    Normal_Range VARCHAR(100),
    CONSTRAINT pk_diagnostic_test PRIMARY KEY (Test_ID),
    CONSTRAINT fk_test_department FOREIGN KEY (Department_ID)
      REFERENCES Department(Department_ID) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT ck_test_cost CHECK (Cost >= 0)
);

-- 12. Test_Record
CREATE TABLE Test_Record (
    Test_Record_ID INT NOT NULL,
    Patient_ID INT NOT NULL,
    Test_ID INT NOT NULL,
    Test_Date DATE NOT NULL,
    Status VARCHAR(25) NOT NULL DEFAULT 'Ordered',
    Result TEXT,
    Remarks VARCHAR(255),
    CONSTRAINT pk_test_record PRIMARY KEY (Test_Record_ID),
    CONSTRAINT fk_test_record_patient FOREIGN KEY (Patient_ID)
      REFERENCES Patient(Patient_ID) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_test_record_test FOREIGN KEY (Test_ID)
      REFERENCES Diagnostic_Test(Test_ID) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT ck_test_record_status CHECK
      (Status IN ('Ordered','Sample Collected','Completed','Cancelled'))
);

-- 13. Bill
CREATE TABLE Bill (
    Bill_ID INT NOT NULL,
    Patient_ID INT NOT NULL,
    Bill_Date DATE NOT NULL,
    Consultation_Charge DECIMAL(10,2) NOT NULL DEFAULT 0,
    Room_Charge DECIMAL(10,2) NOT NULL DEFAULT 0,
    Diagnostic_Charge DECIMAL(10,2) NOT NULL DEFAULT 0,
    Medicine_Charge DECIMAL(10,2) NOT NULL DEFAULT 0,
    Payment_Status VARCHAR(20) NOT NULL DEFAULT 'Unpaid',
    CONSTRAINT pk_bill PRIMARY KEY (Bill_ID),
    CONSTRAINT fk_bill_patient FOREIGN KEY (Patient_ID)
      REFERENCES Patient(Patient_ID) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT ck_bill_charges CHECK
      (Consultation_Charge >= 0 AND Room_Charge >= 0 AND
       Diagnostic_Charge >= 0 AND Medicine_Charge >= 0),
    CONSTRAINT ck_bill_payment_status CHECK
      (Payment_Status IN ('Unpaid','Partially Paid','Paid'))
);

-- ============================================================================
-- PHASE 3: SAMPLE DATA INSERTION
-- Insert parent-table records before child-table records.
-- ============================================================================

INSERT INTO Department VALUES
(10, 'Cardiology', 'Block A', 'Heart and circulatory care'),
(20, 'Pathology', 'Block B', 'Laboratory testing');

INSERT INTO Patient VALUES
(101, 'Aarav Mehta', '2001-04-12', 'Male', '9876501001',
 'aarav@example.com', 'Sector 8', 'Chandigarh', 'Chandigarh', '160009', 'B+', '9876501991'),
(102, 'Riya Kapoor', '1999-09-25', 'Female', '9876501002',
 'riya@example.com', 'Model Town', 'Rajpura', 'Punjab', '140401', 'O+', '9876501992');

INSERT INTO Patient_Phone VALUES
(101, '9876501009'),
(102, '9876501010');

INSERT INTO Doctor VALUES
(201, 10, 'Dr. Neha Sharma', 'MBBS, MD', 'Cardiology', '9811100201',
 'neha.sharma@hospital.test', 800.00, '2021-06-01', 'Active'),
(202, 20, 'Dr. Kabir Singh', 'MBBS, MD', 'Pathology', '9811100202',
 'kabir.singh@hospital.test', 500.00, '2022-02-15', 'Active');

INSERT INTO Appointment
(Appointment_ID, Patient_ID, Doctor_ID, Appointment_Date, Appointment_Time,
 Status, Reason, Created_Date)
VALUES
(301, 101, 201, '2026-11-15', '10:00:00', 'Scheduled', 'Routine check-up', '2026-11-12'),
(302, 102, 202, '2026-11-15', '11:00:00', 'Scheduled', 'Blood report review', '2026-11-12');

INSERT INTO Room VALUES
(401, 'A-101', 'General', 1, 1500.00, 'Occupied'),
(402, 'B-202', 'Private', 2, 3000.00, 'Available');

INSERT INTO Admission VALUES
(501, 101, 401, '2026-11-10', NULL, 'Emergency', 'Observation', 'Admitted');

INSERT INTO Prescription VALUES
(601, 101, 201, '2026-11-12', 'Take medicines after food', 'Review after one week');

INSERT INTO Medicine VALUES
(701, 'Paracetamol 500 mg', 'Analgesic', 2.50, 200, '2027-12-31'),
(702, 'Aspirin 75 mg', 'Antiplatelet', 3.00, 150, '2027-08-31');

INSERT INTO Prescription_Medicine VALUES
(601, 701, 10, '500 mg', 'Twice daily', '5 days'),
(601, 702, 5, '75 mg', 'Once daily', '5 days');

INSERT INTO Diagnostic_Test VALUES
(801, 20, 'Complete Blood Count', 'Blood Test', 450.00, 'Lab reference range'),
(802, 20, 'Lipid Profile', 'Blood Test', 700.00, 'Lab reference range');

INSERT INTO Test_Record VALUES
(901, 101, 801, '2026-11-12', 'Completed', 'Within expected range', 'Sample processed'),
(902, 102, 802, '2026-11-12', 'Ordered', NULL, 'Awaiting sample');

INSERT INTO Bill VALUES
(1001, 101, '2026-11-12', 800.00, 1500.00, 450.00, 25.00, 'Partially Paid'),
(1002, 102, '2026-11-12', 500.00, 0.00, 700.00, 0.00, 'Unpaid');

-- ============================================================================
-- PHASE 2 / PHASE 3: BILL TOTAL VIEW
-- The view calculates Total_Amount instead of storing a duplicate value.
-- ============================================================================

CREATE OR REPLACE VIEW Bill_Total_View AS
SELECT Bill_ID, Patient_ID, Bill_Date,
       Consultation_Charge, Room_Charge, Diagnostic_Charge, Medicine_Charge,
       (Consultation_Charge + Room_Charge + Diagnostic_Charge + Medicine_Charge)
          AS Total_Amount,
       Payment_Status
FROM Bill;

-- ============================================================================
-- PHASE 3: VERIFICATION QUERIES AND JOINS
-- ============================================================================

SHOW TABLES;

DESCRIBE Patient;
DESCRIBE Prescription_Medicine;
DESCRIBE Bill;

-- Appointment, patient, doctor and department details.
SELECT p.Patient_ID, p.Name AS Patient_Name,
       a.Appointment_Date, a.Appointment_Time,
       d.Name AS Doctor_Name, dep.Department_Name
FROM Appointment a
JOIN Patient p ON a.Patient_ID = p.Patient_ID
JOIN Doctor d ON a.Doctor_ID = d.Doctor_ID
JOIN Department dep ON d.Department_ID = dep.Department_ID;

-- Prescription and medicine details.
SELECT pr.Prescription_ID, p.Name AS Patient_Name,
       m.Medicine_Name, pm.Quantity, pm.Dosage, pm.Frequency, pm.Duration
FROM Prescription pr
JOIN Patient p ON pr.Patient_ID = p.Patient_ID
JOIN Prescription_Medicine pm ON pr.Prescription_ID = pm.Prescription_ID
JOIN Medicine m ON pm.Medicine_ID = m.Medicine_ID;

-- Diagnostic test records.
SELECT tr.Test_Record_ID, p.Name AS Patient_Name,
       dt.Test_Name, tr.Test_Date, tr.Status, tr.Result
FROM Test_Record tr
JOIN Patient p ON tr.Patient_ID = p.Patient_ID
JOIN Diagnostic_Test dt ON tr.Test_ID = dt.Test_ID;

-- Bills with patient names and calculated totals.
SELECT b.Bill_ID, p.Name AS Patient_Name, v.Total_Amount, v.Payment_Status
FROM Bill_Total_View v
JOIN Bill b ON v.Bill_ID = b.Bill_ID
JOIN Patient p ON b.Patient_ID = p.Patient_ID;

-- View output.
SELECT * FROM Bill_Total_View;

-- Row counts for all 13 tables.
SELECT 'Department' AS Table_Name, COUNT(*) AS Row_Count FROM Department
UNION ALL SELECT 'Patient', COUNT(*) FROM Patient
UNION ALL SELECT 'Patient_Phone', COUNT(*) FROM Patient_Phone
UNION ALL SELECT 'Doctor', COUNT(*) FROM Doctor
UNION ALL SELECT 'Appointment', COUNT(*) FROM Appointment
UNION ALL SELECT 'Room', COUNT(*) FROM Room
UNION ALL SELECT 'Admission', COUNT(*) FROM Admission
UNION ALL SELECT 'Prescription', COUNT(*) FROM Prescription
UNION ALL SELECT 'Medicine', COUNT(*) FROM Medicine
UNION ALL SELECT 'Prescription_Medicine', COUNT(*) FROM Prescription_Medicine
UNION ALL SELECT 'Diagnostic_Test', COUNT(*) FROM Diagnostic_Test
UNION ALL SELECT 'Test_Record', COUNT(*) FROM Test_Record
UNION ALL SELECT 'Bill', COUNT(*) FROM Bill;

-- ============================================================================
-- PHASE 4: CURSORS, PROCEDURES, FUNCTIONS AND TRIGGERS
-- Drop old Phase 4 objects first so this section can be rerun.
-- ============================================================================

DROP TRIGGER IF EXISTS trg_pm_before_insert_stock_check;
DROP TRIGGER IF EXISTS trg_admission_before_update_room_check;

DROP PROCEDURE IF EXISTS sp_process_daily_appointments;
DROP PROCEDURE IF EXISTS sp_monitor_medicine_stock;
DROP PROCEDURE IF EXISTS sp_book_patient_appointment;
DROP PROCEDURE IF EXISTS sp_generate_patient_bill;

DROP FUNCTION IF EXISTS fn_calculate_bill_amount;
DROP FUNCTION IF EXISTS fn_medicine_stock_status;

DELIMITER $$

-- ----------------------------------------------------------------------------
-- CURSOR 1: Daily Appointment Processing
-- ----------------------------------------------------------------------------
CREATE PROCEDURE sp_process_daily_appointments(IN p_date DATE)
BEGIN
    DECLARE v_done INT DEFAULT 0;
    DECLARE v_appointment_id INT;
    DECLARE v_patient_name VARCHAR(100);
    DECLARE v_doctor_name VARCHAR(100);
    DECLARE v_appointment_time TIME;
    DECLARE v_status VARCHAR(20);
    DECLARE v_processed INT DEFAULT 0;

    DECLARE appointment_cursor CURSOR FOR
        SELECT a.Appointment_ID, p.Name, d.Name, a.Appointment_Time, a.Status
        FROM Appointment a
        JOIN Patient p ON p.Patient_ID = a.Patient_ID
        JOIN Doctor d ON d.Doctor_ID = a.Doctor_ID
        WHERE a.Appointment_Date = p_date
        ORDER BY a.Appointment_Time;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        SELECT 'Error while processing daily appointments.' AS Error_Message;
    END;

    DROP TEMPORARY TABLE IF EXISTS tmp_daily_appointment_report;
    CREATE TEMPORARY TABLE tmp_daily_appointment_report (
        Appointment_ID INT,
        Patient_Name VARCHAR(100),
        Doctor_Name VARCHAR(100),
        Appointment_Time TIME,
        Appointment_Status VARCHAR(20)
    );

    OPEN appointment_cursor;

    appointment_loop: LOOP
        FETCH appointment_cursor INTO v_appointment_id,
            v_patient_name, v_doctor_name, v_appointment_time, v_status;

        IF v_done = 1 THEN
            LEAVE appointment_loop;
        END IF;

        INSERT INTO tmp_daily_appointment_report
        VALUES (v_appointment_id, v_patient_name, v_doctor_name,
                v_appointment_time, v_status);

        SET v_processed = v_processed + 1;
    END LOOP;

    CLOSE appointment_cursor;

    SELECT * FROM tmp_daily_appointment_report;
    SELECT v_processed AS Total_Appointments_Processed;
END$$

-- ----------------------------------------------------------------------------
-- CURSOR 2: Medicine Stock Monitoring
-- ----------------------------------------------------------------------------
CREATE PROCEDURE sp_monitor_medicine_stock(IN p_threshold INT)
BEGIN
    DECLARE v_done INT DEFAULT 0;
    DECLARE v_medicine_id INT;
    DECLARE v_medicine_name VARCHAR(100);
    DECLARE v_stock INT;
    DECLARE v_restock_count INT DEFAULT 0;

    DECLARE medicine_cursor CURSOR FOR
        SELECT Medicine_ID, Medicine_Name, Stock_Quantity
        FROM Medicine
        WHERE Stock_Quantity <= p_threshold
        ORDER BY Stock_Quantity, Medicine_Name;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        SELECT 'Error while checking medicine stock.' AS Error_Message;
    END;

    DROP TEMPORARY TABLE IF EXISTS tmp_restock_report;
    CREATE TEMPORARY TABLE tmp_restock_report (
        Medicine_ID INT,
        Medicine_Name VARCHAR(100),
        Available_Stock INT,
        Action_Required VARCHAR(30)
    );

    OPEN medicine_cursor;

    stock_loop: LOOP
        FETCH medicine_cursor INTO v_medicine_id, v_medicine_name, v_stock;

        IF v_done = 1 THEN
            LEAVE stock_loop;
        END IF;

        INSERT INTO tmp_restock_report
        VALUES (v_medicine_id, v_medicine_name, v_stock, 'Restock Required');

        SET v_restock_count = v_restock_count + 1;
    END LOOP;

    CLOSE medicine_cursor;

    SELECT * FROM tmp_restock_report;
    SELECT v_restock_count AS Medicines_Requiring_Restock;
END$$

-- ----------------------------------------------------------------------------
-- STORED PROCEDURE 1: Book Patient Appointment
-- ----------------------------------------------------------------------------
CREATE PROCEDURE sp_book_patient_appointment(
    IN p_appointment_id INT,
    IN p_patient_id INT,
    IN p_doctor_id INT,
    IN p_date DATE,
    IN p_time TIME,
    IN p_reason VARCHAR(255),
    OUT p_result VARCHAR(150)
)
BEGIN
    DECLARE v_patient_count INT DEFAULT 0;
    DECLARE v_doctor_count INT DEFAULT 0;
    DECLARE v_doctor_status VARCHAR(20);

    DECLARE EXIT HANDLER FOR 1062
    BEGIN
        SET p_result = 'Booking rejected: doctor slot or ID already used.';
    END;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        SET p_result = 'Booking failed because of a database or validation error.';
    END;

    SELECT COUNT(*) INTO v_patient_count
    FROM Patient
    WHERE Patient_ID = p_patient_id;

    SELECT COUNT(*), MAX(Status) INTO v_doctor_count, v_doctor_status
    FROM Doctor
    WHERE Doctor_ID = p_doctor_id;

    IF v_patient_count = 0 THEN
        SET p_result = 'Booking rejected: patient does not exist.';
    ELSEIF v_doctor_count = 0 THEN
        SET p_result = 'Booking rejected: doctor does not exist.';
    ELSEIF v_doctor_status <> 'Active' THEN
        SET p_result = 'Booking rejected: selected doctor is not active.';
    ELSE
        INSERT INTO Appointment
            (Appointment_ID, Patient_ID, Doctor_ID, Appointment_Date,
             Appointment_Time, Status, Reason, Created_Date)
        VALUES
            (p_appointment_id, p_patient_id, p_doctor_id, p_date,
             p_time, 'Scheduled', p_reason, CURDATE());

        SET p_result = 'Appointment booked successfully.';
    END IF;
END$$

-- ----------------------------------------------------------------------------
-- STORED PROCEDURE 2: Generate Patient Bill
-- ----------------------------------------------------------------------------
CREATE PROCEDURE sp_generate_patient_bill(
    IN p_bill_id INT,
    OUT p_patient_id INT,
    OUT p_total_amount DECIMAL(10,2),
    OUT p_result VARCHAR(150)
)
BEGIN
    DECLARE v_found INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        SET p_result = 'Unable to retrieve bill due to a database error.';
        SET p_patient_id = NULL;
        SET p_total_amount = NULL;
    END;

    SELECT COUNT(*) INTO v_found
    FROM Bill
    WHERE Bill_ID = p_bill_id;

    IF v_found = 0 THEN
        SET p_result = 'Bill ID was not found.';
        SET p_patient_id = NULL;
        SET p_total_amount = 0.00;
    ELSE
        SELECT Patient_ID,
               (Consultation_Charge + Room_Charge +
                Diagnostic_Charge + Medicine_Charge)
        INTO p_patient_id, p_total_amount
        FROM Bill
        WHERE Bill_ID = p_bill_id;

        SET p_result = 'Bill details retrieved successfully.';
    END IF;
END$$

-- ----------------------------------------------------------------------------
-- FUNCTION 1: Calculate Bill Amount
-- ----------------------------------------------------------------------------
CREATE FUNCTION fn_calculate_bill_amount(
    p_consultation DECIMAL(10,2),
    p_room DECIMAL(10,2),
    p_diagnostic DECIMAL(10,2),
    p_medicine DECIMAL(10,2)
)
RETURNS DECIMAL(10,2)
DETERMINISTIC
BEGIN
    IF p_consultation IS NULL OR p_room IS NULL
       OR p_diagnostic IS NULL OR p_medicine IS NULL
       OR p_consultation < 0 OR p_room < 0
       OR p_diagnostic < 0 OR p_medicine < 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Bill charges must be non-negative and cannot be NULL.';
    END IF;

    RETURN p_consultation + p_room + p_diagnostic + p_medicine;
END$$

-- ----------------------------------------------------------------------------
-- FUNCTION 2: Medicine Stock Status
-- ----------------------------------------------------------------------------
CREATE FUNCTION fn_medicine_stock_status(p_medicine_id INT)
RETURNS VARCHAR(30)
READS SQL DATA
BEGIN
    DECLARE v_stock INT DEFAULT NULL;
    DECLARE v_expiry DATE DEFAULT NULL;
    DECLARE v_not_found INT DEFAULT 0;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_not_found = 1;

    SELECT Stock_Quantity, Expiry_Date
    INTO v_stock, v_expiry
    FROM Medicine
    WHERE Medicine_ID = p_medicine_id;

    IF v_not_found = 1 THEN
        RETURN 'Medicine Not Found';
    ELSEIF v_expiry IS NOT NULL AND v_expiry < CURDATE() THEN
        RETURN 'Expired';
    ELSEIF v_stock = 0 THEN
        RETURN 'Out of Stock';
    ELSEIF v_stock <= 10 THEN
        RETURN 'Low Stock';
    ELSE
        RETURN 'Available';
    END IF;
END$$

-- ----------------------------------------------------------------------------
-- TRIGGER 1: Prescription Medicine Stock Validation
-- ----------------------------------------------------------------------------
CREATE TRIGGER trg_pm_before_insert_stock_check
BEFORE INSERT ON Prescription_Medicine
FOR EACH ROW
BEGIN
    DECLARE v_stock INT DEFAULT NULL;
    DECLARE v_expiry DATE DEFAULT NULL;
    DECLARE v_found INT DEFAULT 0;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_found = 1;

    SELECT Stock_Quantity, Expiry_Date
    INTO v_stock, v_expiry
    FROM Medicine
    WHERE Medicine_ID = NEW.Medicine_ID;

    IF v_found = 1 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Medicine does not exist.';
    ELSEIF NEW.Quantity <= 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Prescription quantity must be greater than zero.';
    ELSEIF v_expiry IS NOT NULL AND v_expiry < CURDATE() THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Expired medicine cannot be prescribed.';
    ELSEIF v_stock < NEW.Quantity THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Insufficient medicine stock for this prescription.';
    ELSE
        UPDATE Medicine
        SET Stock_Quantity = Stock_Quantity - NEW.Quantity
        WHERE Medicine_ID = NEW.Medicine_ID;
    END IF;
END$$

-- ----------------------------------------------------------------------------
-- TRIGGER 2: Admission Room Validation
-- ----------------------------------------------------------------------------
CREATE TRIGGER trg_admission_before_update_room_check
BEFORE UPDATE ON Admission
FOR EACH ROW
BEGIN
    DECLARE v_active_count INT DEFAULT 0;

    IF NEW.Status = 'Admitted' THEN
        IF NEW.Discharge_Date IS NOT NULL
           AND NEW.Discharge_Date < NEW.Admission_Date THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Discharge date cannot be earlier than admission date.';
        END IF;

        SELECT COUNT(*) INTO v_active_count
        FROM Admission
        WHERE Room_ID = NEW.Room_ID
          AND Status = 'Admitted'
          AND Admission_ID <> OLD.Admission_ID;

        IF v_active_count > 0 THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Room is already assigned to another active admission.';
        END IF;
    END IF;
END$$

DELIMITER ;

-- ============================================================================
-- PHASE 4: DEMONSTRATION COMMANDS
-- These calls use IDs and values that exist in the Phase 3 sample data.
-- The appointment booking call creates Appointment_ID 303; do not rerun it
-- unchanged, because the ID will then already exist.
-- ============================================================================

-- Cursor 1: Phase 3 sample appointments are dated 2026-11-15.
CALL sp_process_daily_appointments('2026-11-15');

-- Cursor 2: Stock threshold 160 includes Aspirin (150), not Paracetamol (200).
CALL sp_monitor_medicine_stock(160);

-- Procedure 1: books a new appointment (ID 303).
SET @booking_result = '';
CALL sp_book_patient_appointment(
    303, 101, 201,
    '2026-11-25',
    '12:00:00',
    'Routine follow-up',
    @booking_result
);
SELECT @booking_result AS Booking_Result;

-- Procedure 2: Bill 1001 has the Phase 3 total 2775.00.
SET @patient_id = NULL;
SET @bill_total = NULL;
SET @bill_message = '';
CALL sp_generate_patient_bill(
    1001,
    @patient_id,
    @bill_total,
    @bill_message
);
SELECT @patient_id AS Patient_ID,
       @bill_total AS Total_Amount,
       @bill_message AS Result_Message;

-- Function 1: direct calculation example.
SELECT fn_calculate_bill_amount(800, 0, 450, 45)
       AS Calculated_Bill_Total;

-- Function 2: status for every medicine.
SELECT Medicine_ID, Medicine_Name,
       fn_medicine_stock_status(Medicine_ID) AS Stock_Status
FROM Medicine;

-- ============================================================================
-- PHASE 4: TRIGGER TESTS (SAFE SUCCESS CASES)
-- Run these separately if you want to demonstrate trigger execution.
-- Each successful test is rolled back so the original sample data is restored.
-- ============================================================================

-- Trigger 1: valid prescription medicine row.
-- The trigger temporarily deducts 2 from stock; ROLLBACK restores it.
START TRANSACTION;

INSERT INTO Prescription
(Prescription_ID, Patient_ID, Doctor_ID, Prescription_Date, Instructions, Notes)
VALUES
(602, 102, 201, CURDATE(), 'Test prescription', 'Phase 4 trigger test');

INSERT INTO Prescription_Medicine
(Prescription_ID, Medicine_ID, Quantity, Dosage, Frequency, Duration)
VALUES
(602, 701, 2, '500 mg', 'Once daily', '1 day');

SELECT Medicine_ID, Stock_Quantity
FROM Medicine
WHERE Medicine_ID = 701;

ROLLBACK;

-- Trigger 2: move admission 501 to currently available room 402.
-- The update is rolled back after verification.
START TRANSACTION;

UPDATE Admission
SET Room_ID = 402
WHERE Admission_ID = 501;

SELECT Admission_ID, Room_ID, Status
FROM Admission
WHERE Admission_ID = 501;

ROLLBACK;

-- ============================================================================
-- OPTIONAL NEGATIVE TRIGGER TESTS
-- These statements are intentionally commented out because they should raise
-- custom SQLSTATE 45000 errors. Run one at a time in a test database only.
-- ============================================================================

-- Invalid medicine quantity / insufficient stock test:
-- First create the parent Prescription row:
-- INSERT INTO Prescription
-- (Prescription_ID, Patient_ID, Doctor_ID, Prescription_Date, Instructions, Notes)
-- VALUES (603, 102, 201, CURDATE(), 'Test prescription', 'Negative test');
--
-- Then run this statement; it should be rejected by Trigger 1:
-- INSERT INTO Prescription_Medicine
-- (Prescription_ID, Medicine_ID, Quantity, Dosage, Frequency, Duration)
-- VALUES (603, 701, 999999, '500 mg', 'Once daily', '1 day');

-- Room conflict test (run only in a disposable test database):
-- START TRANSACTION;
-- INSERT INTO Admission
-- (Admission_ID, Patient_ID, Room_ID, Admission_Date, Discharge_Date,
--  Admission_Type, Reason, Status)
-- VALUES (502, 102, 402, CURDATE(), NULL, 'General',
--         'Trigger conflict test', 'Admitted');
--
-- This update should be rejected because room 402 is already assigned:
-- UPDATE Admission SET Room_ID = 402 WHERE Admission_ID = 501;
-- ROLLBACK;

-- ============================================================================
-- FINAL VERIFICATION: PHASE 3 + PHASE 4
-- ============================================================================

USE Hospital_Management;

SHOW TABLES;

SHOW PROCEDURE STATUS
WHERE Db = 'Hospital_Management';

SHOW FUNCTION STATUS
WHERE Db = 'Hospital_Management';

SHOW TRIGGERS FROM Hospital_Management;

SELECT * FROM Bill_Total_View;

SELECT Medicine_ID, Medicine_Name, Stock_Quantity, Expiry_Date
FROM Medicine;

SELECT Admission_ID, Patient_ID, Room_ID, Admission_Date,
       Discharge_Date, Status
FROM Admission;

SELECT DATABASE() AS Current_Database;

-- END OF HOSPITAL MANAGEMENT SYSTEM PROJECT
