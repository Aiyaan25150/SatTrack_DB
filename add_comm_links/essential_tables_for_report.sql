-- essential_tables_for_report.sql
-- Quick script showing ONLY the important tables for your DBMS report
-- Run in MySQL Workbench - takes ~30 seconds, 8 key screenshots

USE satdb;

-- ==========================================================
-- 1. MAIN TABLE: SATELLITE (with related data via JOINs)
-- ==========================================================
SELECT 'SCREENSHOT 1: Main Satellite Table with All Relationships' AS '';
SELECT 
    s.sat_id, 
    s.name AS satellite_name,
    s.norad_id,
    man.name AS manufacturer,
    s.mass_kg,
    s.launch_date,
    st.name AS status,
    o.name AS orbit_type,
    m.name AS mission,
    s.purpose,
    u.name AS created_by
FROM Satellite s
LEFT JOIN Manufacturer man ON s.manufacturer_id = man.manufacturer_id
LEFT JOIN Status st ON s.status_id = st.status_id
LEFT JOIN Orbit o ON s.orbit_id = o.orbit_id
LEFT JOIN Mission m ON s.mission_id = m.mission_id
LEFT JOIN UserAccount u ON s.created_by = u.user_id
ORDER BY s.sat_id
LIMIT 25;

-- ==========================================================
-- 2. LOOKUP/REFERENCE TABLES (All in One Screenshot)
-- ==========================================================
SELECT 'SCREENSHOT 2: Reference Data (Status, Orbit, Manufacturers, Agencies)' AS '';

SELECT 'STATUS TABLE:' AS '';
SELECT * FROM Status;

SELECT 'ORBIT TABLE:' AS '';
SELECT * FROM Orbit;

SELECT 'MANUFACTURERS:' AS '';
SELECT manufacturer_id, name, country FROM Manufacturer;

SELECT 'AGENCIES:' AS '';
SELECT agency_id, name, country FROM Agency;

-- ==========================================================
-- 3. OPERATIONAL TABLES: Maintenance & Communication
-- ==========================================================
SELECT 'SCREENSHOT 3: Maintenance Logs (Recent 15)' AS '';
SELECT 
    ml.log_id,
    s.name AS satellite,
    u.name AS performed_by,
    ml.event_date,
    ml.description,
    ml.severity,
    ml.next_due
FROM MaintenanceLog ml
JOIN Satellite s ON ml.sat_id = s.sat_id
LEFT JOIN UserAccount u ON ml.performed_by = u.user_id
ORDER BY ml.event_date DESC
LIMIT 15;

SELECT 'SCREENSHOT 4: Communication Links (Recent 15)' AS '';
SELECT 
    cl.link_id,
    s.name AS satellite,
    gs.name AS ground_station,
    cl.downlink_band,
    cl.uplink_band,
    cl.last_contact,
    cl.contact_count
FROM CommLink cl
JOIN Satellite s ON cl.sat_id = s.sat_id
JOIN GroundStation gs ON cl.gs_id = gs.gs_id
ORDER BY cl.last_contact DESC
LIMIT 15;

-- ==========================================================
-- 4. AUDIT LOG (Shows Triggers Working)
-- ==========================================================
SELECT 'SCREENSHOT 5: Audit Log (Trigger-Generated Entries)' AS '';
SELECT 
    audit_id,
    table_name,
    operation,
    record_id,
    performed_at,
    note
FROM AuditLog
ORDER BY performed_at DESC
LIMIT 20;

-- ==========================================================
-- 5. VIEWS (Pre-Joined Analytics)
-- ==========================================================
SELECT 'SCREENSHOT 6: Agency Summary View (Aggregation + Functions)' AS '';
SELECT * FROM vw_agency_satellite_summary 
ORDER BY total_satellites DESC;

SELECT 'Ground Station Coverage:' AS '';
SELECT * FROM vw_groundstation_coverage 
ORDER BY satellites_linked DESC;

-- ==========================================================
-- 6. STORED PROCEDURE RESULT
-- ==========================================================
SELECT 'SCREENSHOT 7: Stored Procedure sp_satellite_summary() Output' AS '';
CALL sp_satellite_summary();

-- ==========================================================
-- 7. ADVANCED SQL FEATURES (Functions + Window Functions)
-- ==========================================================
SELECT 'SCREENSHOT 8: Advanced SQL Features' AS '';

-- Custom Functions Demo
SELECT 'Functions: fn_satellite_age() and fn_is_active()' AS '';
SELECT 
    s.sat_id,
    s.name,
    s.launch_date,
    st.name AS status,
    fn_satellite_age(s.sat_id) AS age_years,
    fn_is_active(s.sat_id) AS is_active
FROM Satellite s
JOIN Status st ON s.status_id = st.status_id
ORDER BY age_years DESC
LIMIT 10;

-- Window Function Demo
SELECT 'Window Function: DENSE_RANK() for Manufacturer Rankings' AS '';
SELECT 
    man.name AS manufacturer,
    COUNT(s.sat_id) AS satellite_count,
    DENSE_RANK() OVER (ORDER BY COUNT(s.sat_id) DESC) AS rank
FROM Manufacturer man
LEFT JOIN Satellite s ON man.manufacturer_id = s.manufacturer_id
GROUP BY man.name
ORDER BY rank;

-- Self Join Demo
SELECT 'Self Join: Satellite Pairs by Same Manufacturer' AS '';
SELECT 
    s1.name AS satellite_1,
    s2.name AS satellite_2,
    man.name AS manufacturer
FROM Satellite s1
JOIN Satellite s2 ON s1.manufacturer_id = s2.manufacturer_id 
                  AND s1.sat_id < s2.sat_id
JOIN Manufacturer man ON s1.manufacturer_id = man.manufacturer_id
LIMIT 10;

-- ==========================================================
-- 8. DATABASE METADATA (Schema Overview)
-- ==========================================================
SELECT 'SCREENSHOT BONUS: Triggers List (Shows Validation & Audit Triggers)' AS '';
SHOW TRIGGERS FROM satdb;

-- Summary Statistics
SELECT 'Database Summary:' AS '';
SELECT 
    (SELECT COUNT(*) FROM Satellite) AS total_satellites,
    (SELECT COUNT(*) FROM Mission) AS total_missions,
    (SELECT COUNT(*) FROM Agency) AS total_agencies,
    (SELECT COUNT(*) FROM GroundStation) AS total_ground_stations,
    (SELECT COUNT(*) FROM CommLink) AS total_comm_links,
    (SELECT COUNT(*) FROM MaintenanceLog) AS total_maintenance_logs,
    (SELECT COUNT(*) FROM AuditLog) AS total_audit_entries;

-- ==========================================================
SELECT 'DONE! Take 8 screenshots (or 7 + bonus triggers)' AS '';
-- ==========================================================
