# Clinic Booking System Database

## 📌 Project Overview
This project implements a **relational database management system (RDBMS)** for a **Clinic Booking System** using **MySQL**.  
The system manages patients, doctors, appointments, treatments, prescriptions, medications, invoices, and payments.

It demonstrates:
- Proper schema design
- Use of **constraints** (PRIMARY KEY, FOREIGN KEY, NOT NULL, UNIQUE)
- Handling of **one-to-one**, **one-to-many**, and **many-to-many** relationships
- Sample data population for quick testing

---

## 🏗️ Database Schema
### Entities
1. **Patients** – Stores patient details.  
2. **Doctors** – Stores doctor details & specialties.  
3. **Appointments** – Links patients and doctors with scheduled dates.  
4. **Treatments** – Records treatments given during appointments.  
5. **Medications** – List of available medicines with pricing.  
6. **Prescriptions** – Links treatments to medications with dosage instructions.  
7. **Invoices** – Billing records for treatments/prescriptions.  
8. **Payments** – Tracks payment history and methods.

### Relationships
- **One-to-Many**:  
  - A patient can have many appointments.  
  - A doctor can attend many appointments.  
  - An appointment can have multiple treatments.  
- **Many-to-Many**:  
  - Treatments and medications (via prescriptions).  
- **One-to-One**:  
  - Each invoice has one payment record.

---

## ⚙️ Installation & Setup
1. **Clone or download** the project folder.  
2. Open your **MySQL Workbench** or CLI.  
3. Run the SQL script:
   ```sql
   SOURCE clinic_booking_system.sql;
   
This will:
- Create the database clinic_booking_system
- Create all tables with constraints
- Populate the tables with sample data

---

## 🧪 Testing the Database

Here are some example queries you can run:

```SQL
-- 1. List all patients with their appointments
SELECT p.first_name, p.last_name, a.appointment_date, d.first_name AS doctor
FROM appointments a
JOIN patients p ON a.patient_id = p.patient_id
JOIN doctors d ON a.doctor_id = d.doctor_id;

-- 2. Show all prescriptions for a patient
SELECT p.first_name, p.last_name, m.name AS medication, pr.dosage, pr.duration
FROM prescriptions pr
JOIN treatments t ON pr.treatment_id = t.treatment_id
JOIN appointments a ON t.appointment_id = a.appointment_id
JOIN patients p ON a.patient_id = p.patient_id
JOIN medications m ON pr.medication_id = m.medication_id
WHERE p.patient_id = 1;

-- 3. Check invoices and payments
SELECT i.invoice_id, i.total_amount, pay.amount, pay.method
FROM invoices i
JOIN payments pay ON i.invoice_id = pay.invoice_id;

-- 4. Find all upcoming appointments with patient & doctor info
SELECT
    a.appointment_id,
    a.appointment_start,
    a.appointment_end,
    CONCAT(p.first_name, ' ', p.last_name) AS patient_name,
    CONCAT(s.first_name, ' ', s.last_name) AS doctor_name,
    a.status,
    c.name AS clinic_name,
    r.room_code
FROM appointments a
JOIN patients p ON a.patient_id = p.patient_id
JOIN doctors d ON a.doctor_staff_id = d.staff_id
JOIN staff s ON d.staff_id = s.staff_id
JOIN clinics c ON a.clinic_id = c.clinic_id
LEFT JOIN rooms r ON a.room_id = r.room_id
WHERE a.appointment_start >= NOW()
ORDER BY a.appointment_start;
```

---

```
## 📂 File Structure
📁 clinic-booking-system/
 ├── clinic_booking_system.sql   # Main SQL schema + sample data
 ├── README.md                   # Documentation
```
---

## ✅ Features

Structured tables with constraints

Realistic sample data for testing

Demonstrates relationships between entities

Supports billing & payment tracking

---

## 👨‍💻 Author

Falaye Ifeoluwa

Project: Clinic Booking System - Database Management System
