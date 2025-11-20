-- create_triggers.sql
-- Triggers for Satellite DBMS course project
-- Works with schema from create_satdb.sql
-- Make sure: USE satdb;

USE satdb;

-- ==========================================================
-- 1.  Audit triggers for Satellite inserts and updates
-- ==========================================================

DELIMITER $$

CREATE TRIGGER tr_sat_insert
AFTER INSERT ON Satellite
FOR EACH ROW
BEGIN
  INSERT INTO AuditLog(table_name, operation, record_id, performed_by, note)
  VALUES ('Satellite', 'INSERT', NEW.sat_id, NEW.created_by,
          CONCAT('Created satellite "', NEW.name, '"'));
END$$

CREATE TRIGGER tr_sat_update
AFTER UPDATE ON Satellite
FOR EACH ROW
BEGIN
  INSERT INTO AuditLog(table_name, operation, record_id, performed_by, note)
  VALUES ('Satellite', 'UPDATE', NEW.sat_id, NEW.created_by,
          CONCAT('Updated satellite "', NEW.name, '"'));
END$$

-- ==========================================================
-- 2.  Automatically set status to “under-maintenance”
--      for high-severity maintenance entries
-- ==========================================================

CREATE TRIGGER tr_maint_after_insert
AFTER INSERT ON MaintenanceLog
FOR EACH ROW
BEGIN
  DECLARE under_id INT;

  SELECT status_id INTO under_id
  FROM Status WHERE name = 'under-maintenance' LIMIT 1;

  IF NEW.severity = 'high' AND under_id IS NOT NULL THEN
    UPDATE Satellite
       SET status_id = under_id
     WHERE sat_id = NEW.sat_id;
  END IF;

  INSERT INTO AuditLog(table_name, operation, record_id, performed_by, note)
  VALUES ('MaintenanceLog', 'INSERT', NEW.log_id, NEW.performed_by,
          CONCAT('Maintenance entry for satellite ID ', NEW.sat_id));
END$$

-- ==========================================================
-- 3.  Validation triggers for data integrity
-- ==========================================================

-- Prevent duplicate NORAD IDs
CREATE TRIGGER tr_sat_before_insert_norad
BEFORE INSERT ON Satellite
FOR EACH ROW
BEGIN
  DECLARE norad_exists INT DEFAULT 0;
  
  IF NEW.norad_id IS NOT NULL THEN
    SELECT COUNT(*) INTO norad_exists
    FROM Satellite
    WHERE norad_id = NEW.norad_id;
    
    IF norad_exists > 0 THEN
      SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'NORAD ID already exists. Please use a unique NORAD ID.';
    END IF;
  END IF;
END$$

-- Validate satellite name is not empty
CREATE TRIGGER tr_sat_validate_name_insert
BEFORE INSERT ON Satellite
FOR EACH ROW
BEGIN
  IF NEW.name IS NULL OR TRIM(NEW.name) = '' THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'Satellite name cannot be empty.';
  END IF;
END$$

CREATE TRIGGER tr_sat_validate_name_update
BEFORE UPDATE ON Satellite
FOR EACH ROW
BEGIN
  IF NEW.name IS NULL OR TRIM(NEW.name) = '' THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'Satellite name cannot be empty.';
  END IF;
END$$

-- Validate mass is positive
CREATE TRIGGER tr_sat_validate_mass_insert
BEFORE INSERT ON Satellite
FOR EACH ROW
BEGIN
  IF NEW.mass_kg IS NOT NULL AND NEW.mass_kg <= 0 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'Mass must be greater than 0 kg.';
  END IF;
END$$

CREATE TRIGGER tr_sat_validate_mass_update
BEFORE UPDATE ON Satellite
FOR EACH ROW
BEGIN
  IF NEW.mass_kg IS NOT NULL AND NEW.mass_kg <= 0 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'Mass must be greater than 0 kg.';
  END IF;
END$$

-- Validate purpose is not empty
CREATE TRIGGER tr_sat_validate_purpose_insert
BEFORE INSERT ON Satellite
FOR EACH ROW
BEGIN
  IF NEW.purpose IS NULL OR TRIM(NEW.purpose) = '' THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'Purpose cannot be empty.';
  END IF;
END$$

CREATE TRIGGER tr_sat_validate_purpose_update
BEFORE UPDATE ON Satellite
FOR EACH ROW
BEGIN
  IF NEW.purpose IS NULL OR TRIM(NEW.purpose) = '' THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'Purpose cannot be empty.';
  END IF;
END$$

-- Validate maintenance description is not empty
CREATE TRIGGER tr_maint_validate_desc
BEFORE INSERT ON MaintenanceLog
FOR EACH ROW
BEGIN
  IF NEW.description IS NULL OR TRIM(NEW.description) = '' THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'Maintenance description cannot be empty.';
  END IF;
END$$

-- Validate next_due date is not before event_date
CREATE TRIGGER tr_maint_validate_dates
BEFORE INSERT ON MaintenanceLog
FOR EACH ROW
BEGIN
  IF NEW.next_due IS NOT NULL AND NEW.next_due < NEW.event_date THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'Next due date cannot be before event date.';
  END IF;
END$$

-- ==========================================================
-- 4.  Validation trigger:
--      Prevent a satellite launch date earlier than mission
-- ==========================================================

CREATE TRIGGER tr_sat_before_update
BEFORE UPDATE ON Satellite
FOR EACH ROW
BEGIN
  DECLARE mission_launch DATE;
  IF NEW.mission_id IS NOT NULL THEN
    SELECT launch_date INTO mission_launch
      FROM Mission WHERE mission_id = NEW.mission_id LIMIT 1;

    IF mission_launch IS NOT NULL
       AND NEW.launch_date < mission_launch THEN
      SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Satellite launch_date cannot be before mission launch_date';
    END IF;
  END IF;
END$$

-- ==========================================================
-- 5.  Auto-increment contact_count in CommLink on update
-- ==========================================================

CREATE TRIGGER tr_commlink_update
BEFORE UPDATE ON CommLink
FOR EACH ROW
BEGIN
  IF NEW.last_contact <> OLD.last_contact THEN
    SET NEW.contact_count = OLD.contact_count + 1;
  END IF;
END$$

-- ==========================================================
-- 6.  Audit deletes (Satellite + MaintenanceLog)
-- ==========================================================

CREATE TRIGGER tr_sat_delete
AFTER DELETE ON Satellite
FOR EACH ROW
BEGIN
  INSERT INTO AuditLog(table_name, operation, record_id, performed_by, note)
  VALUES ('Satellite', 'DELETE', OLD.sat_id, NULL,
          CONCAT('Satellite "', OLD.name, '" deleted'));
END$$

CREATE TRIGGER tr_maint_delete
AFTER DELETE ON MaintenanceLog
FOR EACH ROW
BEGIN
  INSERT INTO AuditLog(table_name, operation, record_id, performed_by, note)
  VALUES ('MaintenanceLog', 'DELETE', OLD.log_id, OLD.performed_by,
          CONCAT('Maintenance entry deleted for satellite ID ', OLD.sat_id));
END$$

DELIMITER ;

-- End of create_triggers.sql
