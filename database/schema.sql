-- =========================================================================
-- ALYN SHIR Marine Expeditions & Luxury Charters Inc.
-- Production Database Schema & Seed Data (MySQL 8.0+ / MariaDB 10.4+)
-- DOT Accreditation: DOT-ACCR-RO7-2026-8819 | Philippine Coast Guard Registered
-- =========================================================================

CREATE DATABASE IF NOT EXISTS `alynshir_maritime` 
DEFAULT CHARACTER SET utf8mb4 
COLLATE utf8mb4_unicode_ci;

USE `alynshir_maritime`;

SET FOREIGN_KEY_CHECKS = 0;

-- -------------------------------------------------------------------------
-- Table: staff_accounts (Administrative & Operational Role Accounts)
-- -------------------------------------------------------------------------
DROP TABLE IF EXISTS `staff_accounts`;
CREATE TABLE `staff_accounts` (
  `id` VARCHAR(64) NOT NULL,
  `name` VARCHAR(128) NOT NULL,
  `email` VARCHAR(191) NOT NULL,
  `role` VARCHAR(64) NOT NULL,
  `access_level` INT NOT NULL DEFAULT 1,
  `status` ENUM('Active', 'Suspended', 'Awaiting OTP') NOT NULL DEFAULT 'Active',
  `password_hash` VARCHAR(255) NOT NULL DEFAULT '$2b$10$w8T0h/k/9V0Zt85J6KkSnu2U7ZJk.K7qJ4gQ9I1pD5qH7G2G7K9Ge', -- Default: Password123!
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `idx_staff_email` (`email`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- -------------------------------------------------------------------------
-- Table: vessels (Fleet Inventory & Coast Guard Safety Records)
-- -------------------------------------------------------------------------
DROP TABLE IF EXISTS `vessels`;
CREATE TABLE `vessels` (
  `id` VARCHAR(64) NOT NULL,
  `name` VARCHAR(128) NOT NULL,
  `type` VARCHAR(64) NOT NULL,
  `capacity` INT NOT NULL,
  `registration_no` VARCHAR(64) NOT NULL,
  `captain_name` VARCHAR(128) NOT NULL,
  `status` ENUM('Operational', 'In Dock / Ready', 'Maintenance', 'On Expedition') NOT NULL DEFAULT 'Operational',
  `pcg_clearance_date` DATE NOT NULL,
  `life_vests_count` INT NOT NULL,
  `has_epirb` BOOLEAN NOT NULL DEFAULT TRUE,
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `idx_vessel_reg` (`registration_no`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- -------------------------------------------------------------------------
-- Table: tour_packages (Curated Philippine Archipelago Itineraries)
-- -------------------------------------------------------------------------
DROP TABLE IF EXISTS `tour_packages`;
CREATE TABLE `tour_packages` (
  `id` VARCHAR(64) NOT NULL,
  `title` VARCHAR(191) NOT NULL,
  `destination` VARCHAR(128) NOT NULL,
  `region` VARCHAR(64) NOT NULL,
  `duration` VARCHAR(64) NOT NULL,
  `price_php` DECIMAL(12, 2) NOT NULL,
  `max_guests` INT NOT NULL,
  `description` TEXT NOT NULL,
  `inclusions` JSON DEFAULT NULL,
  `exclusions` JSON DEFAULT NULL,
  `is_active` BOOLEAN NOT NULL DEFAULT TRUE,
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- -------------------------------------------------------------------------
-- Table: bookings (Client Expedition Charters)
-- -------------------------------------------------------------------------
DROP TABLE IF EXISTS `bookings`;
CREATE TABLE `bookings` (
  `id` VARCHAR(64) NOT NULL,
  `package_id` VARCHAR(64) DEFAULT NULL,
  `package_title` VARCHAR(191) NOT NULL,
  `destination` VARCHAR(128) NOT NULL,
  `lead_guest_name` VARCHAR(128) NOT NULL,
  `lead_guest_email` VARCHAR(191) NOT NULL,
  `lead_guest_phone` VARCHAR(64) NOT NULL,
  `travel_date` DATE NOT NULL,
  `return_date` DATE DEFAULT NULL,
  `guest_count` INT NOT NULL DEFAULT 1,
  `total_amount_php` DECIMAL(12, 2) NOT NULL,
  `balance_due_php` DECIMAL(12, 2) NOT NULL DEFAULT 0.00,
  `status` ENUM('Pending Review', 'Confirmed', 'Completed', 'Cancelled') NOT NULL DEFAULT 'Confirmed',
  `payment_status` ENUM('Paid Full', 'Partial Deposit', 'Unpaid', 'Refunded') NOT NULL DEFAULT 'Paid Full',
  `manifest_audit_status` ENUM('Needs Manifest Submission', 'Pending Manifest Review', 'Manifest Cleared', 'Needs Manifest Revision') NOT NULL DEFAULT 'Pending Manifest Review',
  `embarkation_status` ENUM('Awaiting Clearance', 'Boarding Pass Ready', 'Checked-In at Pier', 'Embarked & Departed', 'Checked-Out & Completed') NOT NULL DEFAULT 'Awaiting Clearance',
  `departure_dock` VARCHAR(128) NOT NULL DEFAULT 'Private Pier 4, Coron Port',
  `manifest_notes` TEXT DEFAULT NULL,
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_booking_date` (`travel_date`),
  KEY `idx_lead_email` (`lead_guest_email`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- -------------------------------------------------------------------------
-- Table: passengers (Maritime Manifest Passenger Roster)
-- -------------------------------------------------------------------------
DROP TABLE IF EXISTS `passengers`;
CREATE TABLE `passengers` (
  `id` VARCHAR(64) NOT NULL,
  `booking_id` VARCHAR(64) NOT NULL,
  `full_name` VARCHAR(128) NOT NULL,
  `age` INT NOT NULL,
  `gender` ENUM('Male', 'Female', 'Other') NOT NULL,
  `nationality` VARCHAR(64) NOT NULL DEFAULT 'Filipino',
  `emergency_contact` VARCHAR(64) DEFAULT NULL,
  `medical_or_dietary_alert` VARCHAR(255) DEFAULT NULL,
  `id_verified` BOOLEAN NOT NULL DEFAULT FALSE,
  `checked_in` BOOLEAN NOT NULL DEFAULT FALSE,
  `check_in_timestamp` VARCHAR(32) DEFAULT NULL,
  `checked_out` BOOLEAN NOT NULL DEFAULT FALSE,
  `check_out_timestamp` VARCHAR(32) DEFAULT NULL,
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_passenger_booking` (`booking_id`),
  CONSTRAINT `fk_passengers_booking` FOREIGN KEY (`booking_id`) REFERENCES `bookings` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- -------------------------------------------------------------------------
-- Table: otp_dispatches (One-Time Password Database Store)
-- -------------------------------------------------------------------------
DROP TABLE IF EXISTS `otp_dispatches`;
CREATE TABLE `otp_dispatches` (
  `id` INT AUTO_INCREMENT NOT NULL,
  `user_id` VARCHAR(64) NOT NULL,
  `otp_code` VARCHAR(10) NOT NULL,
  `target_email` VARCHAR(191) NOT NULL,
  `expires_at` DATETIME NOT NULL,
  `is_verified` BOOLEAN NOT NULL DEFAULT FALSE,
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_otp_user` (`user_id`),
  KEY `idx_otp_code` (`otp_code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- -------------------------------------------------------------------------
-- Table: payments (Payment Transactions & Financial Gateway)
-- -------------------------------------------------------------------------
DROP TABLE IF EXISTS `payments`;
CREATE TABLE `payments` (
  `id` VARCHAR(64) NOT NULL,
  `booking_id` VARCHAR(64) NOT NULL,
  `reference_number` VARCHAR(128) NOT NULL,
  `amount_php` DECIMAL(12, 2) NOT NULL,
  `payment_method` VARCHAR(64) NOT NULL,
  `payment_status` ENUM('Successful', 'Pending', 'Failed') NOT NULL DEFAULT 'Successful',
  `payer_name` VARCHAR(128) NOT NULL,
  `payer_email` VARCHAR(191) NOT NULL,
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_payment_booking` (`booking_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- -------------------------------------------------------------------------
-- Table: audit_logs (Enterprise Security & Operations Audit Trail)
-- -------------------------------------------------------------------------
DROP TABLE IF EXISTS `audit_logs`;
CREATE TABLE `audit_logs` (
  `id` INT AUTO_INCREMENT NOT NULL,
  `action` VARCHAR(128) NOT NULL,
  `module` VARCHAR(128) NOT NULL,
  `details` TEXT NOT NULL,
  `user_name` VARCHAR(128) NOT NULL,
  `role` VARCHAR(64) NOT NULL,
  `user_email` VARCHAR(191) DEFAULT NULL,
  `ip_address` VARCHAR(64) NOT NULL DEFAULT '127.0.0.1',
  `severity` ENUM('Info', 'Warning', 'Critical', 'Emergency') NOT NULL DEFAULT 'Info',
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_audit_timestamp` (`created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

SET FOREIGN_KEY_CHECKS = 1;

-- =========================================================================
-- SEED DATA: Preloaded Staff, Vessels, Packages & Sample Charters
-- =========================================================================

-- 1. Staff Members (Password for all accounts: Password123!)
INSERT INTO `staff_accounts` (`id`, `name`, `email`, `role`, `access_level`, `status`) VALUES
('usr_superadmin', 'John Raymart Dordines', 'johnraymartdordines@gmail.com', 'Super Admin', 4, 'Active'),
('usr_ops_mgr', 'Prince Erl Benavidez', 'princebenavidez@gmail.com', 'Operations Manager', 3, 'Active'),
('usr_finance', 'Brian Jake B. Tallada', 'briantallada23@gmail.com', 'Finance Officer', 2, 'Active'),
('usr_guide', 'Babyjane G. Latonio', 'babyjanelatonio@gmail.com', 'Tour Guide', 1, 'Active')
ON DUPLICATE KEY UPDATE `name` = VALUES(`name`);

-- 2. Fleet Vessels
INSERT INTO `vessels` (`id`, `name`, `type`, `capacity`, `registration_no`, `captain_name`, `status`, `pcg_clearance_date`, `life_vests_count`) VALUES
('ves_01', 'M/Y ALYN SHIR I', 'Luxury Catamaran 55ft', 24, 'PCG-PAL-2026-001', 'Capt. Mateo Soriano', 'Operational', CURDATE(), 32),
('ves_02', 'M/V Kalayaan Horizons', 'Expedition Banca 48ft', 18, 'PCG-PAL-2026-002', 'Capt. Dante Bituin', 'Operational', CURDATE(), 24),
('ves_03', 'M/Y Pearl of Bacuit', 'VIP Flybridge Cruiser', 14, 'PCG-PAL-2026-003', 'Capt. Leandro Cruz', 'In Dock / Ready', CURDATE(), 20),
('ves_04', 'S/V Apo Horizon', 'Oceanographic Sail Yacht', 12, 'PCG-CEB-2026-004', 'Capt. Isabela Reyes', 'Operational', CURDATE(), 18)
ON DUPLICATE KEY UPDATE `name` = VALUES(`name`);

-- 3. Tour Packages
INSERT INTO `tour_packages` (`id`, `title`, `destination`, `region`, `duration`, `price_php`, `max_guests`, `description`, `inclusions`, `exclusions`) VALUES
('pkg_coron_ultimate', 'Ultimate Coron Island & Shipwreck Expedition', 'Coron, Palawan', 'MIMAROPA', '4 Days / 3 Nights', 48500.00, 12, 
'Premier luxury expedition through Kayangan Lake, Barracuda Lake, Twin Lagoon, and WWII Japanese Imperial Navy Shipwrecks with private dive masters.',
'["Private luxury catamaran charter", "DOT certified expedition guide & dive master", "Gourmet seafood lunches & hydration station", "Full snorkeling gear & reef-safe sunscreen", "Philippine Coast Guard terminal clearance fees"]',
'["International or domestic airfares", "Personal dive computer rental", "Alcoholic champagne selections (available a la carte)"]'),

('pkg_elnido_bacuit', 'El Nido Exclusive Bacuit Bay & Secret Lagoons', 'El Nido, Palawan', 'MIMAROPA', '3 Days / 2 Nights', 56000.00, 10,
'Navigate the emerald waters of Big Lagoon, Secret Lagoon, and Shimizu Island aboard our high-speed luxury power catamaran with private kayak tenders.',
'["Exclusive private vessel charter", "Private sea kayak & paddleboard tenders", "Full chef-curated picnic buffet on Shimizu Beach", "DOT marine protected sanctuary permits", "Coast Guard life safety equipment"]',
'["Gratuities for master and deck crew", "Personal diving insurance"]'),

('pkg_siargao_sohoton', 'Siargao Blue Horizons & Sohoton Jellyfish Sanctuary', 'Siargao, Surigao del Norte', 'Caraga', '4 Days / 3 Nights', 42000.00, 14,
'Cruise to the stingless jellyfish lagoon in Bucas Grande, Sohoton Cove, and pristine sandbars of Naked, Guyam, and Daku islands.',
'["Luxury Banca cruiser with sun deck", "Speedboat transfer to Bucas Grande / Sohoton", "Caving helmets and life vests", "Bespoke beach barbecue banquet", "Terminal and environmental eco-tourism fees"]',
'["Surfboard rentals at Cloud 9", "Domestic flight transfers"]'),

('pkg_cebu_bohol_heritage', 'Central Visayas Moalboal & Bohol Marine Safari', 'Cebu & Bohol', 'Central Visayas', '5 Days / 4 Nights', 62500.00, 16,
'Witness the world-renowned Moalboal Sardine Run, swim with turtles at Pescador Island, and cruise the Loboc River before viewing the Bohol Chocolate Hills.',
'["Twin-engine ocean transfer craft", "Pescador Island marine park permits", "Loboc River lunch cruise with live cultural performance", "Private AC coaster land transfers", "Dedicated DOT Visayas tour master"]',
'["Canyoneering harness shoe rental upgrades", "Personal travel insurance"]'),

('pkg_batanes_winds', 'Batanes Archipelago & Pacific Cliffs Odyssey', 'Basco, Batanes', 'Cagayan Valley', '4 Days / 3 Nights', 68000.00, 8,
'Explore the northernmost paradise of the Philippines: Marlboro Hills, Chamantad-Covabaoan Cove, Sabtang stone houses, and traditional Ivatan fishing.',
'["Local Ivatan sea transport & coaster", "Traditional Ivatan culinary banquets", "Local municipal registration & heritage badges", "Comprehensive safety briefings & PCG clearances"]',
'["Weather delay accommodations (force majeure)", "Personal souvenirs"]');

-- 4. Initial Sample Booking & Roster
INSERT INTO `bookings` (`id`, `package_id`, `package_title`, `destination`, `lead_guest_name`, `lead_guest_email`, `lead_guest_phone`, `travel_date`, `return_date`, `guest_count`, `total_amount_php`, `balance_due_php`, `status`, `payment_status`, `manifest_audit_status`, `embarkation_status`, `departure_dock`) VALUES
('BK-2026-9811', 'pkg_coron_ultimate', 'Ultimate Coron Island & Shipwreck Expedition', 'Coron, Palawan', 'David Alexander Wright', 'david.wright@pacificexpeditions.com', '+63 917 882 1092', DATE_ADD(CURDATE(), INTERVAL 3 DAY), DATE_ADD(CURDATE(), INTERVAL 7 DAY), 3, 145500.00, 0.00, 'Confirmed', 'Paid Full', 'Manifest Cleared', 'Boarding Pass Ready', 'Private Pier 4, Coron Port')
ON DUPLICATE KEY UPDATE `package_title` = VALUES(`package_title`);

INSERT INTO `passengers` (`id`, `booking_id`, `full_name`, `age`, `gender`, `nationality`, `emergency_contact`, `medical_or_dietary_alert`, `id_verified`, `checked_in`, `checked_out`) VALUES
('pax_01', 'BK-2026-9811', 'David Alexander Wright', 38, 'Male', 'British', '+44 7700 900123', 'None', TRUE, FALSE, FALSE),
('pax_02', 'BK-2026-9811', 'Claire Vivienne Wright', 35, 'Female', 'British', '+44 7700 900123', 'Gluten-Free, Shellfish Allergy', TRUE, FALSE, FALSE),
('pax_03', 'BK-2026-9811', 'Ethan Oliver Wright', 11, 'Male', 'British', '+44 7700 900123', 'Mild Asthma (Inhaler on person)', TRUE, FALSE, FALSE)
ON DUPLICATE KEY UPDATE `full_name` = VALUES(`full_name`);

-- 5. Seed Initial Audit Log
INSERT INTO `audit_logs` (`action`, `module`, `details`, `user_name`, `role`, `user_email`, `ip_address`, `severity`) VALUES
('SYSTEM_INITIALIZED', 'Core Kernel', 'MySQL database initialized with ALYN SHIR Maritime tables and DOT-compliant schemas.', 'System Engine', 'Root', 'system@alynshir.ph', '127.0.0.1', 'Info');

COMMIT;
