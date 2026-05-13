-- ============================================
-- GABI12 Pharmacy Management System Database
-- ============================================

CREATE DATABASE IF NOT EXISTS gabi12_pharmacy CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE gabi12_pharmacy;

-- Users / Staff Table
CREATE TABLE IF NOT EXISTS users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) NOT NULL UNIQUE,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    role ENUM('superadmin','admin','pharmacist','cashier') NOT NULL DEFAULT 'cashier',
    phone VARCHAR(20),
    is_active TINYINT(1) DEFAULT 1,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Login/Logout Audit Log
CREATE TABLE IF NOT EXISTS login_logs (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    username VARCHAR(50) NOT NULL,
    login_time DATETIME NOT NULL,
    logout_time DATETIME DEFAULT NULL,
    ip_address VARCHAR(45),
    session_duration VARCHAR(50) DEFAULT NULL,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

-- Medicine Categories
CREATE TABLE IF NOT EXISTS categories (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE,
    description TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Suppliers
CREATE TABLE IF NOT EXISTS suppliers (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(150) NOT NULL,
    contact_person VARCHAR(100),
    email VARCHAR(100),
    phone VARCHAR(20),
    address TEXT,
    is_active TINYINT(1) DEFAULT 1,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Medicines / Products
CREATE TABLE IF NOT EXISTS medicines (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(150) NOT NULL,
    generic_name VARCHAR(150),
    category_id INT,
    supplier_id INT,
    batch_number VARCHAR(50),
    barcode VARCHAR(100) UNIQUE,
    description TEXT,
    unit VARCHAR(30) DEFAULT 'pcs',
    purchase_price DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    selling_price DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    stock_quantity INT NOT NULL DEFAULT 0,
    min_stock_level INT DEFAULT 10,
    expiry_date DATE,
    manufacture_date DATE,
    requires_prescription TINYINT(1) DEFAULT 0,
    is_active TINYINT(1) DEFAULT 1,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (category_id) REFERENCES categories(id) ON DELETE SET NULL,
    FOREIGN KEY (supplier_id) REFERENCES suppliers(id) ON DELETE SET NULL
);

-- Customers
CREATE TABLE IF NOT EXISTS customers (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(100),
    phone VARCHAR(20),
    address TEXT,
    date_of_birth DATE,
    allergies TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Sales / Transactions
CREATE TABLE IF NOT EXISTS sales (
    id INT AUTO_INCREMENT PRIMARY KEY,
    invoice_number VARCHAR(30) NOT NULL UNIQUE,
    customer_id INT DEFAULT NULL,
    served_by INT NOT NULL,
    subtotal DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    discount DECIMAL(10,2) DEFAULT 0.00,
    tax DECIMAL(10,2) DEFAULT 0.00,
    total_amount DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    amount_paid DECIMAL(10,2) DEFAULT 0.00,
    change_amount DECIMAL(10,2) DEFAULT 0.00,
    payment_method ENUM('cash','card','mpesa','insurance') DEFAULT 'cash',
    prescription_number VARCHAR(50),
    notes TEXT,
    sale_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (customer_id) REFERENCES customers(id) ON DELETE SET NULL,
    FOREIGN KEY (served_by) REFERENCES users(id)
);

-- Sale Items
CREATE TABLE IF NOT EXISTS sale_items (
    id INT AUTO_INCREMENT PRIMARY KEY,
    sale_id INT NOT NULL,
    medicine_id INT NOT NULL,
    quantity INT NOT NULL,
    unit_price DECIMAL(10,2) NOT NULL,
    total_price DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (sale_id) REFERENCES sales(id) ON DELETE CASCADE,
    FOREIGN KEY (medicine_id) REFERENCES medicines(id)
);

-- Purchase Orders (Stock In)
CREATE TABLE IF NOT EXISTS purchases (
    id INT AUTO_INCREMENT PRIMARY KEY,
    po_number VARCHAR(30) NOT NULL UNIQUE,
    supplier_id INT,
    ordered_by INT NOT NULL,
    received_by INT DEFAULT NULL,
    status ENUM('pending','received','cancelled') DEFAULT 'pending',
    total_cost DECIMAL(10,2) DEFAULT 0.00,
    order_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    received_date DATETIME DEFAULT NULL,
    notes TEXT,
    FOREIGN KEY (supplier_id) REFERENCES suppliers(id) ON DELETE SET NULL,
    FOREIGN KEY (ordered_by) REFERENCES users(id),
    FOREIGN KEY (received_by) REFERENCES users(id)
);

-- Purchase Items
CREATE TABLE IF NOT EXISTS purchase_items (
    id INT AUTO_INCREMENT PRIMARY KEY,
    purchase_id INT NOT NULL,
    medicine_id INT NOT NULL,
    quantity INT NOT NULL,
    unit_cost DECIMAL(10,2) NOT NULL,
    total_cost DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (purchase_id) REFERENCES purchases(id) ON DELETE CASCADE,
    FOREIGN KEY (medicine_id) REFERENCES medicines(id)
);

-- System Settings
CREATE TABLE IF NOT EXISTS settings (
    id INT AUTO_INCREMENT PRIMARY KEY,
    setting_key VARCHAR(100) NOT NULL UNIQUE,
    setting_value TEXT,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- ============================================
-- DEFAULT SEED DATA
-- ============================================

-- Default admin user (password: Admin@1234)
INSERT INTO users (username, full_name, email, password, role) VALUES
('superadmin', '✨️ Gabi12 Super Admin', 'superadmin@gabi12pharmacy.com', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'superadmin'),
('admin', 'System Administrator', 'admin@gabi12pharmacy.com', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'admin'),
('pharmacist1', 'Dr. Abena Asante', 'abena@gabi12pharmacy.com', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'pharmacist'),
('cashier1', 'Kwame Mensah', 'kwame@gabi12pharmacy.com', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'cashier');

-- Categories
INSERT INTO categories (name, description) VALUES
('Antibiotics', 'Medicines that fight bacterial infections'),
('Analgesics', 'Pain relief medicines'),
('Antivirals', 'Medicines for viral infections'),
('Vitamins & Supplements', 'Nutritional supplements'),
('Antihypertensives', 'Blood pressure medicines'),
('Antidiabetics', 'Diabetes management medicines'),
('Antihistamines', 'Allergy medicines'),
('Antipyretics', 'Fever reducing medicines'),
('Gastrointestinal', 'Digestive system medicines'),
('Dermatology', 'Skin care medicines');

-- Suppliers
INSERT INTO suppliers (name, contact_person, email, phone, address) VALUES
('MedPharma Distributors', 'Alice Njoroge', 'alice@medpharma.co.ke', '+254700111222', 'Industrial Area, Nairobi'),
('HealthLine Supplies', 'Bob Ochieng', 'bob@healthline.co.ke', '+254700333444', 'Mombasa Road, Nairobi'),
('PharmaCare Ltd', 'Carol Mwangi', 'carol@pharmacare.co.ke', '+254700555666', 'Westlands, Nairobi');

-- Sample Medicines
INSERT INTO medicines (name, generic_name, category_id, supplier_id, barcode, unit, purchase_price, selling_price, stock_quantity, min_stock_level, expiry_date, requires_prescription) VALUES
('Amoxicillin 500mg', 'Amoxicillin', 1, 1, 'MED001', 'capsules', 5.50, 12.00, 200, 30, '2026-08-15', 1),
('Paracetamol 500mg', 'Paracetamol', 2, 1, 'MED002', 'tablets', 1.50, 4.00, 500, 50, '2027-01-20', 0),
('Ibuprofen 400mg', 'Ibuprofen', 2, 2, 'MED003', 'tablets', 2.00, 6.00, 300, 40, '2026-11-10', 0),
('Vitamin C 1000mg', 'Ascorbic Acid', 4, 3, 'MED004', 'tablets', 3.00, 8.00, 150, 20, '2027-03-15', 0),
('Metformin 500mg', 'Metformin HCl', 6, 1, 'MED005', 'tablets', 4.00, 10.00, 180, 25, '2026-09-30', 1),
('Amlodipine 5mg', 'Amlodipine', 5, 2, 'MED006', 'tablets', 6.00, 15.00, 120, 20, '2026-12-20', 1),
('Cetirizine 10mg', 'Cetirizine', 7, 3, 'MED007', 'tablets', 2.50, 7.00, 250, 30, '2027-02-28', 0),
('ORS Sachets', 'Oral Rehydration Salts', 9, 1, 'MED008', 'sachets', 1.00, 3.00, 400, 60, '2026-06-30', 0),
('Azithromycin 250mg', 'Azithromycin', 1, 2, 'MED009', 'tablets', 8.00, 20.00, 100, 20, '2026-10-15', 1),
('Omeprazole 20mg', 'Omeprazole', 9, 3, 'MED010', 'capsules', 3.50, 9.00, 220, 30, '2027-04-10', 0);

-- Settings
INSERT INTO settings (setting_key, setting_value) VALUES
('pharmacy_name', '✨️ Gabi12 Pharmacy'),
('pharmacy_tagline', 'Your Trusted Health Partner'),
('pharmacy_address', 'Main Street, Accra, Ghana'),
('pharmacy_phone', '+233242062231'),
('pharmacy_email', 'info@gabi12pharmacy.com'),
('pharmacy_logo_text', '✨️'),
('tax_rate', '0'),
('currency', 'GH₵'),
('low_stock_alert', '10'),
('support_phone', '+233242062231'),
('system_powered_by', '✨️ Gabi12');

-- ============================================
-- MIGRATION: Run these if upgrading existing DB
-- ============================================
-- Update currency to Ghana Cedis
INSERT INTO settings (setting_key, setting_value) VALUES ('currency','GH₵')
    ON DUPLICATE KEY UPDATE setting_value = 'GH₵';
INSERT INTO settings (setting_key, setting_value) VALUES ('pharmacy_tagline','Your Trusted Health Partner')
    ON DUPLICATE KEY UPDATE setting_value = VALUES(setting_value);
INSERT INTO settings (setting_key, setting_value) VALUES ('pharmacy_logo_text','✨️')
    ON DUPLICATE KEY UPDATE setting_value = VALUES(setting_value);
INSERT INTO settings (setting_key, setting_value) VALUES ('support_phone','+233242062231')
    ON DUPLICATE KEY UPDATE setting_value = VALUES(setting_value);
INSERT INTO settings (setting_key, setting_value) VALUES ('system_powered_by','✨️ Gabi12')
    ON DUPLICATE KEY UPDATE setting_value = VALUES(setting_value);
INSERT INTO settings (setting_key, setting_value) VALUES ('tax_rate','0')
    ON DUPLICATE KEY UPDATE setting_value = VALUES(setting_value);

-- ============================================
-- Medicine Returns Table
-- ============================================
CREATE TABLE IF NOT EXISTS medicine_returns (
    id INT AUTO_INCREMENT PRIMARY KEY,
    return_number VARCHAR(30) NOT NULL UNIQUE,
    sale_id INT DEFAULT NULL,
    customer_id INT DEFAULT NULL,
    processed_by INT NOT NULL,
    return_type ENUM('customer_return','expired','damaged','supplier_return') DEFAULT 'customer_return',
    status ENUM('pending','approved','rejected') DEFAULT 'pending',
    total_refund DECIMAL(10,2) DEFAULT 0.00,
    reason TEXT,
    notes TEXT,
    return_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    approved_by INT DEFAULT NULL,
    approved_at DATETIME DEFAULT NULL,
    FOREIGN KEY (sale_id) REFERENCES sales(id) ON DELETE SET NULL,
    FOREIGN KEY (customer_id) REFERENCES customers(id) ON DELETE SET NULL,
    FOREIGN KEY (processed_by) REFERENCES users(id),
    FOREIGN KEY (approved_by) REFERENCES users(id)
);

CREATE TABLE IF NOT EXISTS return_items (
    id INT AUTO_INCREMENT PRIMARY KEY,
    return_id INT NOT NULL,
    medicine_id INT NOT NULL,
    quantity INT NOT NULL,
    unit_price DECIMAL(10,2) NOT NULL,
    refund_amount DECIMAL(10,2) NOT NULL,
    condition_on_return ENUM('good','damaged','expired','partial') DEFAULT 'good',
    restock TINYINT(1) DEFAULT 1,
    FOREIGN KEY (return_id) REFERENCES medicine_returns(id) ON DELETE CASCADE,
    FOREIGN KEY (medicine_id) REFERENCES medicines(id)
);

-- Migration for existing installations
ALTER TABLE medicine_returns MODIFY COLUMN return_type ENUM('customer_return','expired','damaged','supplier_return') DEFAULT 'customer_return';
