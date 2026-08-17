-- =============================================================================
-- Snowflake Auto Data Classification: Setup Tables
-- Schema: AGUHA_DB.CLASSIFICATION
-- =============================================================================

-- Create schema
CREATE SCHEMA IF NOT EXISTS AGUHA_DB.CLASSIFICATION
  COMMENT = 'Auto Data Classification examples';

USE SCHEMA AGUHA_DB.CLASSIFICATION;

-- =============================================================================
-- TABLE 1: CUSTOMER_RECORDS (Retail PII)
-- =============================================================================
CREATE OR REPLACE TABLE CUSTOMER_RECORDS (
    customer_id INT,
    first_name VARCHAR(50),
    last_name VARCHAR(50),
    email VARCHAR(100),
    phone_number VARCHAR(20),
    date_of_birth DATE,
    ssn VARCHAR(11),
    street_address VARCHAR(200),
    city VARCHAR(50),
    state VARCHAR(2),
    zip_code VARCHAR(10),
    credit_card_number VARCHAR(19),
    account_balance DECIMAL(12,2),
    signup_date DATE
);

INSERT INTO CUSTOMER_RECORDS VALUES
(1, 'John', 'Smith', 'john.smith@email.com', '555-123-4567', '1985-03-15', '123-45-6789', '123 Main Street', 'New York', 'NY', '10001', '4111-1111-1111-1111', 15420.50, '2023-01-15'),
(2, 'Sarah', 'Johnson', 'sarah.j@company.org', '555-234-5678', '1990-07-22', '234-56-7890', '456 Oak Avenue', 'Los Angeles', 'CA', '90001', '5500-0000-0000-0004', 8750.00, '2023-02-20'),
(3, 'Michael', 'Williams', 'mwilliams@gmail.com', '555-345-6789', '1978-11-08', '345-67-8901', '789 Pine Road', 'Chicago', 'IL', '60601', '3400-0000-0000-009', 22100.75, '2023-03-10'),
(4, 'Emily', 'Brown', 'emily.brown@yahoo.com', '555-456-7890', '1995-01-30', '456-78-9012', '321 Elm Street', 'Houston', 'TX', '77001', '4111-1111-1111-1111', 5200.25, '2023-04-05'),
(5, 'David', 'Jones', 'djones@outlook.com', '555-567-8901', '1982-09-12', '567-89-0123', '654 Maple Drive', 'Phoenix', 'AZ', '85001', '5500-0000-0000-0004', 31800.00, '2023-05-18'),
(6, 'Jennifer', 'Garcia', 'jgarcia@email.com', '555-678-9012', '1988-04-25', '678-90-1234', '987 Cedar Lane', 'Philadelphia', 'PA', '19101', '3400-0000-0000-009', 12350.50, '2023-06-22'),
(7, 'Robert', 'Martinez', 'rmartinez@corp.net', '555-789-0123', '1975-12-03', '789-01-2345', '147 Birch Court', 'San Antonio', 'TX', '78201', '4111-1111-1111-1111', 45600.00, '2023-07-30'),
(8, 'Lisa', 'Anderson', 'lisa.a@domain.com', '555-890-1234', '1992-06-18', '890-12-3456', '258 Walnut Way', 'San Diego', 'CA', '92101', '5500-0000-0000-0004', 9870.75, '2023-08-14'),
(9, 'James', 'Taylor', 'jtaylor@business.io', '555-901-2345', '1980-08-07', '901-23-4567', '369 Spruce Blvd', 'Dallas', 'TX', '75201', '3400-0000-0000-009', 18500.25, '2023-09-01'),
(10, 'Amanda', 'Thomas', 'athomas@tech.co', '555-012-3456', '1993-02-14', '012-34-5678', '741 Ash Circle', 'San Jose', 'CA', '95101', '4111-1111-1111-1111', 27650.00, '2023-10-10');

-- =============================================================================
-- TABLE 2: EMPLOYEE_DIRECTORY (HR PII + Custom IDs)
-- =============================================================================
CREATE OR REPLACE TABLE EMPLOYEE_DIRECTORY (
    emp_id VARCHAR(10),
    full_name VARCHAR(100),
    work_email VARCHAR(100),
    personal_email VARCHAR(100),
    mobile_phone VARCHAR(20),
    department VARCHAR(50),
    hire_date DATE,
    salary DECIMAL(10,2),
    manager_emp_id VARCHAR(10),
    office_location VARCHAR(100),
    emergency_contact_phone VARCHAR(20),
    tax_id VARCHAR(11),
    bank_routing_number VARCHAR(9),
    bank_account_number VARCHAR(17)
);

INSERT INTO EMPLOYEE_DIRECTORY VALUES
('EMP-10001', 'Alice Cooper', 'alice.cooper@company.com', 'acooper@gmail.com', '555-111-2222', 'Engineering', '2020-01-15', 125000.00, 'EMP-10000', '123 Corporate Blvd, Austin TX', '555-999-8888', '111-22-3333', '021000021', '1234567890123'),
('EMP-10002', 'Bob Dylan', 'bob.dylan@company.com', 'bdylan@yahoo.com', '555-222-3333', 'Marketing', '2019-06-01', 98000.00, 'EMP-10000', '456 Business Park, Denver CO', '555-888-7777', '222-33-4444', '021000021', '2345678901234'),
('EMP-10003', 'Carol King', 'carol.king@company.com', 'cking@outlook.com', '555-333-4444', 'Finance', '2021-03-10', 115000.00, 'EMP-10000', '789 Office Tower, Seattle WA', '555-777-6666', '333-44-5555', '026009593', '3456789012345'),
('EMP-10004', 'Dan Brown', 'dan.brown@company.com', 'dbrown@email.com', '555-444-5555', 'Engineering', '2022-08-20', 135000.00, 'EMP-10001', '123 Corporate Blvd, Austin TX', '555-666-5555', '444-55-6666', '026009593', '4567890123456'),
('EMP-10005', 'Eva Green', 'eva.green@company.com', 'egreen@mail.com', '555-555-6666', 'HR', '2018-11-05', 105000.00, 'EMP-10000', '456 Business Park, Denver CO', '555-555-4444', '555-66-7777', '021000021', '5678901234567'),
('EMP-10006', 'Frank Ocean', 'frank.ocean@company.com', 'focean@proton.me', '555-666-7777', 'Engineering', '2023-02-14', 142000.00, 'EMP-10001', '789 Office Tower, Seattle WA', '555-444-3333', '666-77-8888', '026009593', '6789012345678'),
('EMP-10007', 'Grace Lee', 'grace.lee@company.com', 'glee@gmail.com', '555-777-8888', 'Sales', '2020-09-30', 88000.00, 'EMP-10000', '123 Corporate Blvd, Austin TX', '555-333-2222', '777-88-9999', '021000021', '7890123456789'),
('EMP-10008', 'Henry Ford', 'henry.ford@company.com', 'hford@yahoo.com', '555-888-9999', 'Finance', '2021-12-01', 120000.00, 'EMP-10003', '456 Business Park, Denver CO', '555-222-1111', '888-99-0000', '026009593', '8901234567890');

-- =============================================================================
-- TABLE 3: MEDICAL_RECORDS (Healthcare PII - HIPAA)
-- =============================================================================
CREATE OR REPLACE TABLE MEDICAL_RECORDS (
    patient_id VARCHAR(12),
    patient_name VARCHAR(100),
    date_of_birth DATE,
    gender VARCHAR(10),
    email VARCHAR(100),
    phone VARCHAR(20),
    ssn VARCHAR(11),
    insurance_id VARCHAR(20),
    blood_type VARCHAR(5),
    diagnosis_code VARCHAR(10),
    prescription VARCHAR(200),
    attending_physician VARCHAR(100),
    visit_date DATE,
    copay_amount DECIMAL(8,2)
);

INSERT INTO MEDICAL_RECORDS VALUES
('PAT-2024-001', 'John Smith', '1985-03-15', 'Male', 'jsmith@email.com', '555-123-4567', '123-45-6789', 'INS-BC-12345', 'A+', 'J06.9', 'Amoxicillin 500mg', 'Dr. Sarah Wilson', '2024-01-10', 25.00),
('PAT-2024-002', 'Emily Brown', '1990-07-22', 'Female', 'ebrown@mail.com', '555-234-5678', '234-56-7890', 'INS-AE-23456', 'B-', 'M54.5', 'Ibuprofen 400mg', 'Dr. James Miller', '2024-01-15', 35.00),
('PAT-2024-003', 'Michael Davis', '1978-11-08', 'Male', 'mdavis@corp.net', '555-345-6789', '345-67-8901', 'INS-UH-34567', 'O+', 'E11.9', 'Metformin 1000mg', 'Dr. Sarah Wilson', '2024-02-01', 25.00),
('PAT-2024-004', 'Sarah Johnson', '1995-01-30', 'Female', 'sjohnson@tech.io', '555-456-7890', '456-78-9012', 'INS-CI-45678', 'AB+', 'I10', 'Lisinopril 10mg', 'Dr. Robert Chen', '2024-02-10', 40.00),
('PAT-2024-005', 'David Wilson', '1982-09-12', 'Male', 'dwilson@biz.com', '555-567-8901', '567-89-0123', 'INS-BC-56789', 'A-', 'F32.1', 'Sertraline 50mg', 'Dr. Lisa Park', '2024-02-20', 30.00),
('PAT-2024-006', 'Jennifer Lee', '1988-04-25', 'Female', 'jlee@domain.org', '555-678-9012', '678-90-1234', 'INS-AE-67890', 'B+', 'J45.20', 'Albuterol inhaler', 'Dr. James Miller', '2024-03-05', 25.00);
