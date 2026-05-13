-- ============================================================
-- ✨️ Gabi12 Pharmacy — Quick Update Migration
-- Run this in phpMyAdmin if you already have the DB installed
-- ============================================================

USE gabi12_pharmacy;

-- 1. Update currency to Ghana Cedis
INSERT INTO settings (setting_key, setting_value) VALUES ('currency','GH₵')
    ON DUPLICATE KEY UPDATE setting_value = 'GH₵';

-- 2. Update phone to Gabi12 support number
INSERT INTO settings (setting_key, setting_value) VALUES ('pharmacy_phone','+233242062231')
    ON DUPLICATE KEY UPDATE setting_value = '+233242062231';

INSERT INTO settings (setting_key, setting_value) VALUES ('support_phone','+233242062231')
    ON DUPLICATE KEY UPDATE setting_value = '+233242062231';

-- 3. Add new settings fields (safe to run multiple times)
INSERT INTO settings (setting_key, setting_value) VALUES ('pharmacy_tagline','Your Trusted Health Partner')
    ON DUPLICATE KEY UPDATE setting_value = VALUES(setting_value);

INSERT INTO settings (setting_key, setting_value) VALUES ('pharmacy_logo_text','✨️')
    ON DUPLICATE KEY UPDATE setting_value = VALUES(setting_value);

INSERT INTO settings (setting_key, setting_value) VALUES ('pharmacy_address','Main Street, Accra, Ghana')
    ON DUPLICATE KEY UPDATE setting_value = VALUES(setting_value);

INSERT INTO settings (setting_key, setting_value) VALUES ('tax_rate','0')
    ON DUPLICATE KEY UPDATE setting_value = VALUES(setting_value);

INSERT INTO settings (setting_key, setting_value) VALUES ('system_powered_by','✨️ Gabi12')
    ON DUPLICATE KEY UPDATE setting_value = VALUES(setting_value);

-- 4. Verify all settings
SELECT setting_key, setting_value FROM settings ORDER BY setting_key;

-- ============================================================
-- SUPER ADMIN ROLE MIGRATION
-- Run this if upgrading from previous version
-- ============================================================

-- 1. Add superadmin to role ENUM
ALTER TABLE users MODIFY COLUMN role ENUM('superadmin','admin','pharmacist','cashier') NOT NULL DEFAULT 'cashier';

-- 2. Insert superadmin account (password: Admin@1234 / 'password')
INSERT IGNORE INTO users (username, full_name, email, password, role, is_active)
VALUES (
    'superadmin',
    '✨️ Gabi12 Super Admin',
    'superadmin@gabi12pharmacy.com',
    '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi',
    'superadmin',
    1
);

-- 3. Verify roles
SELECT id, username, full_name, role, is_active FROM users ORDER BY FIELD(role,'superadmin','admin','pharmacist','cashier');
