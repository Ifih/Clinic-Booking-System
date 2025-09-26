-- Clinic Booking System - Database Management System

-- Creates database, tables, and relationship constraints
CREATE DATABASE clinic_booking_db; 
USE clinic_booking_db;

-- ============================
-- Table: roles
-- One-to-Many: role -> staff
-- ============================
CREATE TABLE roles (
    role_id INT AUTO_INCREMENT PRIMARY KEY,
    role_name VARCHAR(50) NOT NULL UNIQUE,
    description VARCHAR(255)
)  ;

-- ============================
-- Table: staff
-- Stores employees, doctors are a subset (separate doctor table)
-- ============================
CREATE TABLE staff (
    staff_id INT AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    email VARCHAR(255) NOT NULL UNIQUE,
    phone VARCHAR(30),
    role_id INT NOT NULL,
    hire_date DATE,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (role_id) REFERENCES roles(role_id) ON UPDATE CASCADE ON DELETE RESTRICT
)  ;

-- ============================
-- Table: specialties
-- Many-to-Many with doctors (doctor_specialties)
-- ============================
CREATE TABLE specialties (
    specialty_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE,
    description VARCHAR(255)
)  ;

-- ============================
-- Table: doctors
-- One-to-One-ish with staff (a staff member can be a doctor)
-- We'll use staff_id FK as the PK to enforce 1-to-1 between staff and doctor details
-- ============================
CREATE TABLE doctors (
    staff_id INT PRIMARY KEY,  -- references staff.staff_id
    license_number VARCHAR(100) NOT NULL UNIQUE,
    years_experience INT UNSIGNED DEFAULT 0,
    bio TEXT,
    FOREIGN KEY (staff_id) REFERENCES staff(staff_id) ON DELETE CASCADE ON UPDATE CASCADE
)  ;

-- Junction table: doctor_specialties (Many-to-Many)
CREATE TABLE doctor_specialties (
    doctor_staff_id INT NOT NULL,
    specialty_id INT NOT NULL,
    PRIMARY KEY (doctor_staff_id, specialty_id),
    FOREIGN KEY (doctor_staff_id) REFERENCES doctors(staff_id) ON DELETE CASCADE ON UPDATE CASCADE,
    FOREIGN KEY (specialty_id) REFERENCES specialties(specialty_id) ON DELETE CASCADE ON UPDATE CASCADE
)  ;

-- ============================
-- Table: patients
-- ============================
CREATE TABLE patients (
    patient_id INT AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    email VARCHAR(255) UNIQUE,
    phone VARCHAR(30),
    birth_date DATE,
    gender ENUM('male','female','other') DEFAULT 'other',
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
)  ;

-- ============================
-- Table: addresses
-- One-to-Many: patient may have multiple addresses
-- Also used for clinic locations if needed
-- ============================
CREATE TABLE addresses (
    address_id INT AUTO_INCREMENT PRIMARY KEY,
    patient_id INT NULL,
    line1 VARCHAR(255) NOT NULL,
    line2 VARCHAR(255),
    city VARCHAR(100),
    state VARCHAR(100),
    postal_code VARCHAR(20),
    country VARCHAR(100) DEFAULT 'Nigeria',
    FOREIGN KEY (patient_id) REFERENCES patients(patient_id) ON DELETE CASCADE ON UPDATE CASCADE
)  ;

-- ============================
-- Table: clinics
-- A physical clinic location
-- ============================
CREATE TABLE clinics (
    clinic_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(150) NOT NULL,
    address VARCHAR(255),
    phone VARCHAR(30),
    email VARCHAR(255),
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
)  ;

-- ============================
-- Table: rooms
-- Rooms in clinics where appointments are held
-- ============================
CREATE TABLE rooms (
    room_id INT AUTO_INCREMENT PRIMARY KEY,
    clinic_id INT NOT NULL,
    room_code VARCHAR(50) NOT NULL,
    capacity INT UNSIGNED DEFAULT 1,
    notes VARCHAR(255),
    UNIQUE (clinic_id, room_code),
    FOREIGN KEY (clinic_id) REFERENCES clinics(clinic_id) ON DELETE CASCADE ON UPDATE CASCADE
)  ;

-- ============================
-- Table: services
-- Services offered (consultation, x-ray, vaccination)
-- ============================
CREATE TABLE services (
    service_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(150) NOT NULL UNIQUE,
    code VARCHAR(50) NOT NULL UNIQUE,
    description VARCHAR(255),
    base_price DECIMAL(10,2) NOT NULL DEFAULT 0.00
)  ;

-- ============================
-- Table: appointments
-- One-to-Many: patient -> appointments
-- One-to-Many: doctor -> appointments (a doctor has many appointments)
-- Many-to-Many: appointments <-> services (appointment_services)
-- ============================
CREATE TABLE appointments (
    appointment_id INT AUTO_INCREMENT PRIMARY KEY,
    patient_id INT NOT NULL,
    doctor_staff_id INT NOT NULL,  -- doctor (references doctors.staff_id)
    clinic_id INT NOT NULL,
    room_id INT,
    appointment_start DATETIME NOT NULL,
    appointment_end DATETIME NOT NULL,
    status ENUM('scheduled','checked_in','in_consultation','completed','cancelled','no_show') NOT NULL DEFAULT 'scheduled',
    reason VARCHAR(255),
    created_by_staff INT,  -- staff who created booking
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    -- prevent exact duplicate start time for same doctor & clinic (soft safeguard)
    UNIQUE KEY uq_doctor_start (doctor_staff_id, appointment_start),
    FOREIGN KEY (patient_id) REFERENCES patients(patient_id) ON DELETE CASCADE ON UPDATE CASCADE,
    FOREIGN KEY (doctor_staff_id) REFERENCES doctors(staff_id) ON DELETE CASCADE ON UPDATE CASCADE,
    FOREIGN KEY (clinic_id) REFERENCES clinics(clinic_id) ON DELETE RESTRICT ON UPDATE CASCADE,
    FOREIGN KEY (room_id) REFERENCES rooms(room_id) ON DELETE SET NULL ON UPDATE CASCADE,
    FOREIGN KEY (created_by_staff) REFERENCES staff(staff_id) ON DELETE SET NULL ON UPDATE CASCADE
)  ;

-- Junction table: appointment_services (Many-to-Many)
CREATE TABLE appointment_services (
    appointment_id INT NOT NULL,
    service_id INT NOT NULL,
    quantity INT UNSIGNED NOT NULL DEFAULT 1,
    unit_price DECIMAL(10,2) NOT NULL, -- capture price at time of appointment
    PRIMARY KEY (appointment_id, service_id),
    FOREIGN KEY (appointment_id) REFERENCES appointments(appointment_id) ON DELETE CASCADE ON UPDATE CASCADE,
    FOREIGN KEY (service_id) REFERENCES services(service_id) ON DELETE RESTRICT ON UPDATE CASCADE
)  ;

-- ============================
-- Table: medical_records
-- One-to-Many: patient -> medical_records
-- Each appointment can optionally be linked to a medical_record
-- ============================
CREATE TABLE medical_records (
    record_id INT AUTO_INCREMENT PRIMARY KEY,
    patient_id INT NOT NULL,
    appointment_id INT,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    diagnosis VARCHAR(255),
    notes TEXT,
    attachments JSON, -- list of file references/metadata if desired
    FOREIGN KEY (patient_id) REFERENCES patients(patient_id) ON DELETE CASCADE ON UPDATE CASCADE,
    FOREIGN KEY (appointment_id) REFERENCES appointments(appointment_id) ON DELETE SET NULL ON UPDATE CASCADE
)  ;

-- ============================
-- Table: prescriptions
-- One-to-Many: medical_record -> prescriptions
-- ============================
CREATE TABLE prescriptions (
    prescription_id INT AUTO_INCREMENT PRIMARY KEY,
    record_id INT NOT NULL,
    prescribed_by_staff INT NOT NULL, -- staff (doctor)
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    instructions TEXT,
    notes TEXT,
    FOREIGN KEY (record_id) REFERENCES medical_records(record_id) ON DELETE CASCADE ON UPDATE CASCADE,
    FOREIGN KEY (prescribed_by_staff) REFERENCES staff(staff_id) ON DELETE RESTRICT ON UPDATE CASCADE
)  ;

-- ============================
-- Table: medications
-- Master list of medications
-- ============================
CREATE TABLE medications (
    medication_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(200) NOT NULL,
    generic_name VARCHAR(200),
    manufacturer VARCHAR(200),
    form VARCHAR(100), -- tablet, syrup, injection
    UNIQUE (name, manufacturer)
)  ;

-- Junction: prescription_medications (Many-to-Many with dosage & quantity)
CREATE TABLE prescription_medications (
    prescription_id INT NOT NULL,
    medication_id INT NOT NULL,
    dose VARCHAR(100) NOT NULL, -- e.g. "500 mg"
    frequency VARCHAR(100),     -- e.g. "twice daily"
    duration VARCHAR(100),      -- e.g. "5 days"
    quantity INT UNSIGNED DEFAULT 1,
    PRIMARY KEY (prescription_id, medication_id),
    FOREIGN KEY (prescription_id) REFERENCES prescriptions(prescription_id) ON DELETE CASCADE ON UPDATE CASCADE,
    FOREIGN KEY (medication_id) REFERENCES medications(medication_id) ON DELETE RESTRICT ON UPDATE CASCADE
)  ;

-- ============================
-- Table: invoices
-- One-to-One with appointments; an invoice can be created for an appointment
-- ============================
CREATE TABLE invoices (
    invoice_id INT AUTO_INCREMENT PRIMARY KEY,
    appointment_id INT UNIQUE, -- an appointment may have zero/one invoice
    patient_id INT NOT NULL,
    total_amount DECIMAL(12,2) NOT NULL DEFAULT 0.00,
    status ENUM('unpaid','paid','partial','cancelled') NOT NULL DEFAULT 'unpaid',
    issued_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    paid_at TIMESTAMP NULL,
    FOREIGN KEY (appointment_id) REFERENCES appointments(appointment_id) ON DELETE SET NULL ON UPDATE CASCADE,
    FOREIGN KEY (patient_id) REFERENCES patients(patient_id) ON DELETE CASCADE ON UPDATE CASCADE
)  ;

-- Line items for invoices (One-to-Many)
CREATE TABLE invoice_items (
    invoice_item_id INT AUTO_INCREMENT PRIMARY KEY,
    invoice_id INT NOT NULL,
    description VARCHAR(255) NOT NULL,
    quantity INT UNSIGNED NOT NULL DEFAULT 1,
    unit_price DECIMAL(12,2) NOT NULL DEFAULT 0.00,
    line_total DECIMAL(12,2) GENERATED ALWAYS AS (quantity * unit_price) STORED,
    FOREIGN KEY (invoice_id) REFERENCES invoices(invoice_id) ON DELETE CASCADE ON UPDATE CASCADE
)  ;

-- ============================
-- Table: payments
-- One-to-Many: invoice -> payments
-- ============================
CREATE TABLE payments (
    payment_id INT AUTO_INCREMENT PRIMARY KEY,
    invoice_id INT NOT NULL,
    paid_by_patient_id INT,
    amount DECIMAL(12,2) NOT NULL,
    method ENUM('cash','card','transfer','insurance') NOT NULL DEFAULT 'cash',
    payment_date TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    transaction_ref VARCHAR(255),
    FOREIGN KEY (invoice_id) REFERENCES invoices(invoice_id) ON DELETE CASCADE ON UPDATE CASCADE,
    FOREIGN KEY (paid_by_patient_id) REFERENCES patients(patient_id) ON DELETE SET NULL ON UPDATE CASCADE
)  ;

-- ============================
-- Table: insurances
-- Patient insurance info
-- ============================
CREATE TABLE insurances (
    insurance_id INT AUTO_INCREMENT PRIMARY KEY,
    patient_id INT NOT NULL,
    provider_name VARCHAR(255) NOT NULL,
    policy_number VARCHAR(255) NOT NULL,
    valid_from DATE,
    valid_to DATE,
    UNIQUE (provider_name, policy_number),
    FOREIGN KEY (patient_id) REFERENCES patients(patient_id) ON DELETE CASCADE ON UPDATE CASCADE
)  ;

-- ============================
-- Table: doctor_availabilities
-- Simple schedule blocks for doctors
-- One-to-Many: doctor -> availabilities
-- ============================
CREATE TABLE doctor_availabilities (
    availability_id INT AUTO_INCREMENT PRIMARY KEY,
    doctor_staff_id INT NOT NULL,
    clinic_id INT NOT NULL,
    weekday TINYINT NOT NULL COMMENT '0=Sunday .. 6=Saturday',
    start_time TIME NOT NULL,
    end_time TIME NOT NULL,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    FOREIGN KEY (doctor_staff_id) REFERENCES doctors(staff_id) ON DELETE CASCADE ON UPDATE CASCADE,
    FOREIGN KEY (clinic_id) REFERENCES clinics(clinic_id) ON DELETE CASCADE ON UPDATE CASCADE
)  ;

-- ============================
-- Useful indexes (performance)
-- ============================
CREATE INDEX idx_patient_lastname ON patients(last_name);
CREATE INDEX idx_appointment_patient ON appointments(patient_id);
CREATE INDEX idx_appointment_doctor_start ON appointments(doctor_staff_id, appointment_start);
CREATE INDEX idx_invoice_patient ON invoices(patient_id);


-- =======================================
-- Sample Data for Clinic Booking DB
-- =======================================

-- Roles
INSERT INTO roles (role_name, description) VALUES
('Admin','System administrator'),
('Reception','Front desk'),
('Doctor','Clinical doctor'),
('Nurse','Nursing staff');

-- Staff
INSERT INTO staff (first_name,last_name,email,phone,role_id,hire_date) VALUES
('Grace','Eze','grace.eze@example.com','+2348010000003',1,'2017-10-01'), -- Admin
('Tunde','Balogun','tunde.balogun@example.com','+2348010000002',2,'2020-02-15'), -- Reception
('Aisha','Okoro','aisha.okoro@example.com','+2348010000001',3,'2018-05-01'), -- Doctor
('David','Olawale','david.olawale@example.com','+2348010000004',3,'2019-03-10'), -- Doctor
('Ngozi','Ibrahim','ngozi.ibrahim@example.com','+2348010000005',4,'2021-01-20'); -- Nurse

-- Doctors (linked to staff_id 3 & 4)
INSERT INTO doctors (staff_id,license_number,years_experience,bio) VALUES
(3,'DOC-0001',8,'General Practitioner with focus on family medicine'),
(4,'DOC-0002',5,'Dermatologist with experience in skin treatments');

-- Specialties
INSERT INTO specialties (name, description) VALUES
('General Practice','Primary care'),
('Pediatrics','Children healthcare'),
('Dermatology','Skin and hair'),
('Cardiology','Heart-related care');

-- Doctor Specialties
INSERT INTO doctor_specialties (doctor_staff_id,specialty_id) VALUES
(3,1), -- Aisha = GP
(4,3); -- David = Dermatology

-- Clinics
INSERT INTO clinics (name,address,phone,email) VALUES
('Medi Clinic Lagos','12 Health St, Lagos','+2348090000000','lagos@mediclinic.ng'),
('Medi Clinic Abuja','22 Wellness Ave, Abuja','+2348090000001','abuja@mediclinic.ng');

-- Rooms
INSERT INTO rooms (clinic_id,room_code,capacity,notes) VALUES
(1,'R101',1,'Consultation room'),
(1,'R102',1,'X-ray room'),
(2,'A201',2,'Multi-purpose room');

-- Patients
INSERT INTO patients (first_name,last_name,email,phone,birth_date,gender) VALUES
('John','Doe','john.doe@example.com','+2347010000000','1990-01-20','male'),
('Mary','Johnson','mary.johnson@example.com','+2347010000001','1985-05-12','female'),
('Samuel','Ade','samuel.ade@example.com','+2347010000002','2002-09-15','male');

-- Addresses
INSERT INTO addresses (patient_id,line1,city,state,postal_code,country) VALUES
(1,'123 Main St','Lagos','Lagos','100001','Nigeria'),
(2,'45 Queen St','Abuja','FCT','900001','Nigeria'),
(3,'78 King Road','Ibadan','Oyo','200001','Nigeria');

-- Services
INSERT INTO services (name,code,description,base_price) VALUES
('Consultation','CONS','Doctor consultation',5000.00),
('Blood Test','BLOOD','Standard blood panel',2500.00),
('X-Ray','XRAY','Radiology X-Ray',7000.00),
('Vaccination','VACC','Routine vaccination',3000.00);

-- Appointments
INSERT INTO appointments (patient_id,doctor_staff_id,clinic_id,room_id,appointment_start,appointment_end,reason,created_by_staff)
VALUES
(1,3,1,1,'2025-10-02 09:00:00','2025-10-02 09:30:00','Routine checkup',2),
(2,4,1,2,'2025-10-02 10:00:00','2025-10-02 10:45:00','Skin rash consultation',2),
(3,3,2,3,'2025-10-03 11:00:00','2025-10-03 11:30:00','Fever and cough',2);

-- Appointment Services
INSERT INTO appointment_services (appointment_id,service_id,quantity,unit_price) VALUES
(1,1,1,5000.00), -- Consultation for John
(2,1,1,5000.00), -- Consultation for Mary
(2,3,1,7000.00), -- X-Ray for Mary
(3,1,1,5000.00), -- Consultation for Samuel
(3,2,1,2500.00); -- Blood test for Samuel

-- Medical Records
INSERT INTO medical_records (patient_id,appointment_id,diagnosis,notes) VALUES
(1,1,'Healthy','Routine checkup, no issues'),
(2,2,'Dermatitis','Prescribed ointment, ordered X-ray'),
(3,3,'Suspected malaria','Blood test ordered, waiting results');

-- Prescriptions
INSERT INTO prescriptions (record_id,prescribed_by_staff,instructions,notes) VALUES
(2,4,'Apply ointment twice daily','Avoid sunlight'),
(3,3,'Take medication after meals','Hydrate properly');

-- Medications
INSERT INTO medications (name,generic_name,manufacturer,form) VALUES
('Paracetamol 500mg','Paracetamol','Emzor','Tablet'),
('Amoxicillin 250mg','Amoxicillin','GSK','Capsule'),
('Hydrocortisone Cream','Hydrocortisone','PharmaCare','Cream');

-- Prescription Medications
INSERT INTO prescription_medications (prescription_id,medication_id,dose,frequency,duration,quantity) VALUES
(1,3,'Apply small amount','Twice daily','7 days',1),
(2,1,'500 mg','Thrice daily','5 days',15),
(2,2,'250 mg','Twice daily','7 days',14);

-- Invoices
INSERT INTO invoices (appointment_id,patient_id,total_amount,status) VALUES
(1,1,5000.00,'paid'),
(2,2,12000.00,'unpaid'),
(3,3,7500.00,'partial');

-- Invoice Items
INSERT INTO invoice_items (invoice_id,description,quantity,unit_price) VALUES
(1,'Consultation Fee',1,5000.00),
(2,'Consultation Fee',1,5000.00),
(2,'X-Ray Fee',1,7000.00),
(3,'Consultation Fee',1,5000.00),
(3,'Blood Test Fee',1,2500.00);

-- Payments
INSERT INTO payments (invoice_id,paid_by_patient_id,amount,method,transaction_ref) VALUES
(1,1,5000.00,'card','TXN12345'),
(3,3,4000.00,'cash','TXN12346');

-- Insurances
INSERT INTO insurances (patient_id,provider_name,policy_number,valid_from,valid_to) VALUES
(2,'NHIS','NHIS-001','2025-01-01','2025-12-31'),
(3,'AXA Mansard','AXA-123','2025-02-01','2025-12-31');

-- Doctor Availabilities
INSERT INTO doctor_availabilities (doctor_staff_id,clinic_id,weekday,start_time,end_time) VALUES
(3,1,1,'09:00:00','13:00:00'), -- Monday morning Aisha
(3,1,3,'14:00:00','18:00:00'), -- Wednesday afternoon Aisha
(4,2,2,'10:00:00','16:00:00'); -- Tuesday David in Abuja