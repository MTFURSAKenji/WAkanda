-- Fishpond Lease Management System - Initialization Script
-- Target Engine: MySQL / MariaDB

CREATE DATABASE IF NOT EXISTS fishpond_management;
USE fishpond_management;

-- 0. Users: Authentication and Authorization
CREATE TABLE IF NOT EXISTS users (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    full_name VARCHAR(100),
    role ENUM('Admin', 'Staff') DEFAULT 'Staff',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- 1. Lessees: Individuals or organizations leasing the ponds
CREATE TABLE IF NOT EXISTS lessees (
    lessee_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    contact_person VARCHAR(255),
    phone_number VARCHAR(50),
    email VARCHAR(255) UNIQUE NOT NULL,
    address TEXT,
    registration_date DATE DEFAULT (CURRENT_DATE),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- 2. Fishponds: The physical assets/ponds being managed
CREATE TABLE IF NOT EXISTS fishponds (
    pond_id INT AUTO_INCREMENT PRIMARY KEY,
    pond_name VARCHAR(255) NOT NULL UNIQUE,
    location TEXT NOT NULL,
    size_acres DECIMAL(10, 2) NOT NULL,
    depth_meters DECIMAL(10, 2),
    status ENUM('Available', 'Leased', 'Under Maintenance', 'Decommissioned') DEFAULT 'Available',
    last_maintenance_date DATE,
    notes TEXT,
    INDEX idx_pond_status (status)
) ENGINE=InnoDB;

-- 3. Leases: Agreements linking Lessees to specific Fishponds
CREATE TABLE IF NOT EXISTS leases (
    lease_id INT AUTO_INCREMENT PRIMARY KEY,
    pond_id INT NOT NULL,
    lessee_id INT NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    rent_amount_per_period DECIMAL(12, 2) NOT NULL,
    payment_frequency ENUM('Monthly', 'Quarterly', 'Annually', 'One-time') NOT NULL,
    status ENUM('Active', 'Expired', 'Terminated', 'Pending') DEFAULT 'Pending',
    agreement_details TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

    -- Relationships
    CONSTRAINT fk_lease_pond FOREIGN KEY (pond_id) 
        REFERENCES fishponds(pond_id) ON DELETE RESTRICT,
    CONSTRAINT fk_lease_lessee FOREIGN KEY (lessee_id) 
        REFERENCES lessees(lessee_id) ON DELETE RESTRICT,
    
    -- Logical Checks
    CONSTRAINT chk_dates CHECK (end_date >= start_date),
    
    INDEX idx_lease_dates (start_date, end_date),
    INDEX idx_lease_status (status)
) ENGINE=InnoDB;

-- 4. Payments: Tracking financial transactions per lease
CREATE TABLE IF NOT EXISTS payments (
    payment_id INT AUTO_INCREMENT PRIMARY KEY,
    lease_id INT NOT NULL,
    payment_date DATE NOT NULL,
    amount_paid DECIMAL(12, 2) NOT NULL,
    payment_method VARCHAR(100),
    receipt_number VARCHAR(255) UNIQUE,
    notes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_payment_lease FOREIGN KEY (lease_id) 
        REFERENCES leases(lease_id) ON DELETE CASCADE,
    
    INDEX idx_payment_date (payment_date)
) ENGINE=InnoDB;

-- 5. Inspections: Monitoring pond health and compliance
CREATE TABLE IF NOT EXISTS inspections (
    inspection_id INT AUTO_INCREMENT PRIMARY KEY,
    pond_id INT NOT NULL,
    inspection_date DATE NOT NULL,
    inspector_name VARCHAR(255),
    water_quality_notes TEXT,
    pond_condition_notes TEXT,
    recommendations TEXT,
    next_inspection_date DATE,

    CONSTRAINT fk_inspection_pond FOREIGN KEY (pond_id) 
        REFERENCES fishponds(pond_id) ON DELETE CASCADE,
    
    INDEX idx_inspection_date (inspection_date)
) ENGINE=InnoDB;

-- Optional: Insert a sample pond to get started
-- INSERT INTO fishponds (pond_name, location, size_acres, status) 
-- VALUES ('North Basin 01', 'Sector A - Primary Field', 5.50, 'Available');