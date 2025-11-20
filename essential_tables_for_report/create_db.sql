-- create_satdb.sql
-- Creates the satellite DB schema for the DBMS course project
-- Aligned to the ER diagram provided by the user. (See uploaded ERD.) :contentReference[oaicite:1]{index=1}
-- Tested for MySQL 8.0 (Workbench).
-- Run this file first (before triggers/procs/views/seed data).

SET FOREIGN_KEY_CHECKS = 0;

DROP DATABASE IF EXISTS satdb;
CREATE DATABASE IF NOT EXISTS satdb CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE satdb;

-- =========================
-- Lookup tables
-- =========================

CREATE TABLE IF NOT EXISTS Status (
  status_id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(32) NOT NULL UNIQUE
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS Orbit (
  orbit_id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(64) NOT NULL UNIQUE,
  altitude_km_min INT,
  altitude_km_max INT,
  description TEXT
) ENGINE=InnoDB;

-- =========================
-- Core actor tables
-- =========================

CREATE TABLE IF NOT EXISTS UserAccount (
  user_id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(120) NOT NULL,
  email VARCHAR(150) NOT NULL UNIQUE,
  role VARCHAR(64) DEFAULT 'engineer',
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS Manufacturer (
  manufacturer_id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(150) NOT NULL,
  country VARCHAR(80),
  website VARCHAR(200),
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS Agency (
  agency_id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(150) NOT NULL,
  country VARCHAR(80),
  contact_email VARCHAR(150),
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- =========================
-- Launch vehicles and missions
-- =========================

CREATE TABLE IF NOT EXISTS LaunchVehicle (
  lv_id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(150) NOT NULL,
  manufacturer_id INT,
  family VARCHAR(100),
  capacity_kg INT,
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_lv_manufacturer FOREIGN KEY (manufacturer_id)
    REFERENCES Manufacturer(manufacturer_id) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS Mission (
  mission_id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(150) NOT NULL,
  launch_date DATE,
  lv_id INT,
  launch_site VARCHAR(200),
  description TEXT,
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_mission_lv FOREIGN KEY (lv_id)
    REFERENCES LaunchVehicle(lv_id) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB;

-- =========================
-- Satellite and relationships
-- =========================

CREATE TABLE IF NOT EXISTS Satellite (
  sat_id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(150) NOT NULL,
  norad_id INT UNIQUE,
  manufacturer_id INT,
  mass_kg DECIMAL(10,2),
  launch_date DATE,
  status_id INT,
  orbit_id INT,
  mission_id INT,
  purpose VARCHAR(255),
  created_by INT,
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT fk_sat_manufacturer FOREIGN KEY (manufacturer_id)
    REFERENCES Manufacturer(manufacturer_id) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT fk_sat_status FOREIGN KEY (status_id)
    REFERENCES Status(status_id) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT fk_sat_orbit FOREIGN KEY (orbit_id)
    REFERENCES Orbit(orbit_id) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT fk_sat_mission FOREIGN KEY (mission_id)
    REFERENCES Mission(mission_id) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT fk_sat_createdby FOREIGN KEY (created_by)
    REFERENCES UserAccount(user_id) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB;

-- Satellite <-> Agency many-to-many (role = owner/operator/customer)
CREATE TABLE IF NOT EXISTS SatelliteAgency (
  sat_id INT NOT NULL,
  agency_id INT NOT NULL,
  role ENUM('owner','operator','customer') DEFAULT 'operator',
  assigned_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (sat_id, agency_id),
  CONSTRAINT fk_sa_sat FOREIGN KEY (sat_id) REFERENCES Satellite(sat_id) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT fk_sa_agency FOREIGN KEY (agency_id) REFERENCES Agency(agency_id) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;

-- =========================
-- Ground stations and communication links
-- =========================

CREATE TABLE IF NOT EXISTS GroundStation (
  gs_id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(150) NOT NULL,
  latitude DECIMAL(9,6),
  longitude DECIMAL(9,6),
  country VARCHAR(80),
  freq_bands VARCHAR(200),
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS CommLink (
  link_id INT AUTO_INCREMENT PRIMARY KEY,
  sat_id INT NOT NULL,
  gs_id INT NOT NULL,
  downlink_band VARCHAR(50),
  uplink_band VARCHAR(50),
  first_contact DATETIME,
  last_contact DATETIME,
  contact_count INT DEFAULT 0,
  CONSTRAINT fk_cl_sat FOREIGN KEY (sat_id) REFERENCES Satellite(sat_id) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT fk_cl_gs FOREIGN KEY (gs_id) REFERENCES GroundStation(gs_id) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;

-- =========================
-- Maintenance logs and audit log
-- =========================

CREATE TABLE IF NOT EXISTS MaintenanceLog (
  log_id INT AUTO_INCREMENT PRIMARY KEY,
  sat_id INT NOT NULL,
  performed_by INT,
  event_date DATETIME NOT NULL,
  description TEXT,
  next_due DATETIME,
  severity ENUM('low','medium','high') DEFAULT 'low',
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_maint_sat FOREIGN KEY (sat_id) REFERENCES Satellite(sat_id) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT fk_maint_user FOREIGN KEY (performed_by) REFERENCES UserAccount(user_id) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS AuditLog (
  audit_id INT AUTO_INCREMENT PRIMARY KEY,
  table_name VARCHAR(100) NOT NULL,
  operation ENUM('INSERT','UPDATE','DELETE','TRIGGER','PROC') NOT NULL,
  record_id VARCHAR(100),
  performed_by INT,
  performed_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  note TEXT,
  CONSTRAINT fk_audit_user FOREIGN KEY (performed_by) REFERENCES UserAccount(user_id) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB;

-- =========================
-- Useful indexes
-- =========================
CREATE INDEX idx_sat_status ON Satellite(status_id);
CREATE INDEX idx_sat_orbit ON Satellite(orbit_id);
CREATE INDEX idx_mission_launch_date ON Mission(launch_date);
CREATE INDEX idx_cl_sat ON CommLink(sat_id);
CREATE INDEX idx_cl_gs ON CommLink(gs_id);
CREATE INDEX idx_maint_sat ON MaintenanceLog(sat_id);
CREATE INDEX idx_sa_agency ON SatelliteAgency(agency_id);

-- =========================
-- Seed minimal lookup values for Status and Orbit (so triggers/procs can reference)
-- =========================

INSERT INTO Status (name)
VALUES 
  ('planned'),
  ('active'),
  ('inactive'),
  ('deorbited'),
  ('under-maintenance'),
  ('in-orbit-spare')
AS new
ON DUPLICATE KEY UPDATE name = new.name;

INSERT INTO Orbit (name, altitude_km_min, altitude_km_max, description)
VALUES
  ('LEO', 160, 2000, 'Low Earth Orbit'),
  ('MEO', 2000, 35786, 'Medium Earth Orbit'),
  ('GEO', 35786, 35786, 'Geostationary Orbit'),
  ('HEO', 35787, 40000, 'High Earth Elliptical Orbit'),
  ('Sun-synchronous', 600, 800, 'Sun-synchronous orbit (commonly used for Earth observation)')
AS new
ON DUPLICATE KEY UPDATE
  altitude_km_min = new.altitude_km_min,
  altitude_km_max = new.altitude_km_max,
  description = new.description;

SET FOREIGN_KEY_CHECKS = 1;
