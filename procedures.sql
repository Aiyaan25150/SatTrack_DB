-- procedures.sql
-- Stored procedures and functions for Satellite DBMS
-- Works with the schema from create_satdb.sql
-- Compatible with MySQL 8.0 (no CREATE OR REPLACE)

USE satdb;

-- ==========================================================
-- 1. FUNCTION: fn_satellite_age
--     Returns number of years since satellite launch
-- ==========================================================

DROP FUNCTION IF EXISTS fn_satellite_age;
DELIMITER $$

CREATE FUNCTION fn_satellite_age(p_sat_id INT)
RETURNS INT
DETERMINISTIC
BEGIN
  DECLARE yrs INT DEFAULT NULL;
  SELECT FLOOR(TIMESTAMPDIFF(MONTH, launch_date, CURDATE())/12)
    INTO yrs
    FROM Satellite
   WHERE sat_id = p_sat_id;
  RETURN IFNULL(yrs, 0);
END$$
DELIMITER ;

-- ==========================================================
-- 2. FUNCTION: fn_is_active
--     Returns 1 if satellite status is 'active', else 0
-- ==========================================================

DROP FUNCTION IF EXISTS fn_is_active;
DELIMITER $$

CREATE FUNCTION fn_is_active(p_sat_id INT)
RETURNS TINYINT
DETERMINISTIC
BEGIN
  DECLARE st_name VARCHAR(32);
  SELECT s2.name
    INTO st_name
    FROM Satellite s1
    JOIN Status s2 ON s1.status_id = s2.status_id
   WHERE s1.sat_id = p_sat_id
   LIMIT 1;

  RETURN IF(st_name = 'active', 1, 0);
END$$
DELIMITER ;

-- ==========================================================
-- 3. PROCEDURE: sp_add_satellite
--     Adds a new satellite and writes an audit log entry
-- ==========================================================

DROP PROCEDURE IF EXISTS sp_add_satellite;
DELIMITER $$

CREATE PROCEDURE sp_add_satellite (
  IN p_name VARCHAR(150),
  IN p_norad INT,
  IN p_manufacturer INT,
  IN p_mass DECIMAL(10,2),
  IN p_launch_date DATE,
  IN p_status INT,
  IN p_orbit INT,
  IN p_mission INT,
  IN p_purpose VARCHAR(255),
  IN p_created_by INT
)
BEGIN
  INSERT INTO Satellite(
      name, norad_id, manufacturer_id, mass_kg,
      launch_date, status_id, orbit_id, mission_id,
      purpose, created_by)
  VALUES (
      p_name, p_norad, p_manufacturer, p_mass,
      p_launch_date, p_status, p_orbit, p_mission,
      p_purpose, p_created_by
  );

  INSERT INTO AuditLog(table_name, operation, record_id, performed_by, note)
  VALUES('Satellite', 'PROC', LAST_INSERT_ID(), p_created_by,
         CONCAT('sp_add_satellite() - added satellite "', p_name, '"'));
END$$
DELIMITER ;

-- ==========================================================
-- 4. PROCEDURE: sp_record_maintenance
--     Adds maintenance entry and updates satellite status
-- ==========================================================

DROP PROCEDURE IF EXISTS sp_record_maintenance;
DELIMITER $$

CREATE PROCEDURE sp_record_maintenance (
  IN p_sat_id INT,
  IN p_user_id INT,
  IN p_event_date DATETIME,
  IN p_desc TEXT,
  IN p_next_due DATETIME,
  IN p_severity ENUM('low','medium','high')
)
BEGIN
  DECLARE under_id INT;

  INSERT INTO MaintenanceLog(sat_id, performed_by, event_date, description, next_due, severity)
  VALUES(p_sat_id, p_user_id, p_event_date, p_desc, p_next_due, p_severity);

  IF p_severity = 'high' THEN
    SELECT status_id INTO under_id
      FROM Status WHERE name = 'under-maintenance' LIMIT 1;

    IF under_id IS NOT NULL THEN
      UPDATE Satellite SET status_id = under_id WHERE sat_id = p_sat_id;
    END IF;
  END IF;

  INSERT INTO AuditLog(table_name, operation, record_id, performed_by, note)
  VALUES('MaintenanceLog', 'PROC', LAST_INSERT_ID(), p_user_id,
         CONCAT('sp_record_maintenance() for satellite ID ', p_sat_id));
END$$
DELIMITER ;

-- ==========================================================
-- 5. PROCEDURE: sp_transfer_ownership
--     Transfers ownership between agencies
-- ==========================================================

DROP PROCEDURE IF EXISTS sp_transfer_ownership;
DELIMITER $$

CREATE PROCEDURE sp_transfer_ownership (
  IN p_sat_id INT,
  IN p_old_agency INT,
  IN p_new_agency INT
)
BEGIN
  DELETE FROM SatelliteAgency
   WHERE sat_id = p_sat_id
     AND agency_id = p_old_agency
     AND role = 'owner';

  INSERT INTO SatelliteAgency(sat_id, agency_id, role)
  VALUES(p_sat_id, p_new_agency, 'owner');

  INSERT INTO AuditLog(table_name, operation, record_id, note)
  VALUES('SatelliteAgency', 'PROC',
         CONCAT('sat:', p_sat_id),
         CONCAT('Ownership transferred from agency ', p_old_agency, ' to ', p_new_agency));
END$$
DELIMITER ;

-- ==========================================================
-- 6. PROCEDURE: sp_satellite_summary
--     Returns a joined summary for dashboards
-- ==========================================================

DROP PROCEDURE IF EXISTS sp_satellite_summary;
DELIMITER $$

CREATE PROCEDURE sp_satellite_summary()
BEGIN
  SELECT s.sat_id,
         s.name AS satellite_name,
         man.name AS manufacturer,
         st.name AS status,
         o.name AS orbit,
         fn_satellite_age(s.sat_id) AS age_years,
         (SELECT COUNT(*) FROM MaintenanceLog m WHERE m.sat_id = s.sat_id) AS maint_events
    FROM Satellite s
    LEFT JOIN Manufacturer man ON s.manufacturer_id = man.manufacturer_id
    LEFT JOIN Status st        ON s.status_id = st.status_id
    LEFT JOIN Orbit o          ON s.orbit_id = o.orbit_id
   ORDER BY s.name;
END$$
DELIMITER ;

-- ==========================================================
-- 7. PROCEDURE: sp_purge_inactive
--     Deletes old inactive satellites and logs the action
-- ==========================================================

DROP PROCEDURE IF EXISTS sp_purge_inactive;
DELIMITER $$

CREATE PROCEDURE sp_purge_inactive (IN p_cutoff_year INT)
BEGIN
  DECLARE deleted_count INT DEFAULT 0;

  DELETE FROM Satellite
   WHERE status_id = (SELECT status_id FROM Status WHERE name='inactive' LIMIT 1)
     AND launch_date < MAKEDATE(p_cutoff_year, 1);

  SET deleted_count = ROW_COUNT();

  INSERT INTO AuditLog(table_name, operation, record_id, note)
  VALUES('Satellite','PROC',CONCAT('count:',deleted_count),
         CONCAT('sp_purge_inactive() deleted ', deleted_count, ' old inactive satellites'));
END$$
DELIMITER ;

-- End of procedures.sql
