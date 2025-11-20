-- visualize_all_tables.sql
-- Run this script in MySQL Workbench to view all tables for report screenshots
-- Each query shows sample data from every table in the satdb database

USE satdb;

-- ==========================================================
-- 1. LOOKUP TABLES (Reference Data)
-- ==========================================================

-- Status Table
SELECT '=== STATUS TABLE ===' AS '';
SELECT * FROM Status;

-- Orbit Table
SELECT '=== ORBIT TABLE ===' AS '';
SELECT * FROM Orbit;

-- ==========================================================
-- 2. CORE ACTOR TABLES (People & Organizations)
-- ==========================================================

-- UserAccount Table
SELECT '=== USERACCOUNT TABLE ===' AS '';
SELECT user_id, name, email, role, created_at FROM UserAccount;

-- Manufacturer Table
SELECT '=== MANUFACTURER TABLE ===' AS '';
SELECT manufacturer_id, name, country, website, created_at FROM Manufacturer;

-- Agency Table
SELECT '=== AGENCY TABLE ===' AS '';
SELECT agency_id, name, country, contact_email, created_at FROM Agency;

-- ==========================================================
-- 3. LAUNCH INFRASTRUCTURE
-- ==========================================================

-- LaunchVehicle Table
SELECT '=== LAUNCHVEHICLE TABLE ===' AS '';
SELECT lv_id, name, manufacturer_id, family, capacity_kg, created_at FROM LaunchVehicle;

-- Mission Table
SELECT '=== MISSION TABLE ===' AS '';
SELECT mission_id, name, launch_date, lv_id, launch_site, 
       LEFT(description, 50) AS description_preview, created_at 
FROM Mission 
LIMIT 20;

-- ==========================================================
-- 4. SATELLITE TABLE (Main Entity)
-- ==========================================================

-- Satellite Table (First 30 records with full details)
SELECT '=== SATELLITE TABLE (First 30) ===' AS '';
SELECT sat_id, name, norad_id, manufacturer_id, mass_kg, 
       launch_date, status_id, orbit_id, mission_id, 
       LEFT(purpose, 40) AS purpose_preview, created_by, created_at
FROM Satellite 
ORDER BY sat_id
LIMIT 30;

-- Satellite Table Statistics
SELECT '=== SATELLITE STATISTICS ===' AS '';
SELECT 
    COUNT(*) AS total_satellites,
    COUNT(DISTINCT manufacturer_id) AS manufacturers,
    COUNT(DISTINCT status_id) AS statuses,
    COUNT(DISTINCT orbit_id) AS orbits,
    ROUND(AVG(mass_kg), 2) AS avg_mass_kg,
    MIN(launch_date) AS earliest_launch,
    MAX(launch_date) AS latest_launch
FROM Satellite;

-- ==========================================================
-- 5. RELATIONSHIP TABLES
-- ==========================================================

-- SatelliteAgency Table (Many-to-Many: Satellites <-> Agencies)
SELECT '=== SATELLITEAGENCY TABLE (First 20) ===' AS '';
SELECT sa.sat_id, s.name AS satellite_name, 
       sa.agency_id, a.name AS agency_name, 
       sa.role, sa.assigned_at
FROM SatelliteAgency sa
JOIN Satellite s ON sa.sat_id = s.sat_id
JOIN Agency a ON sa.agency_id = a.agency_id
LIMIT 20;

-- ==========================================================
-- 6. COMMUNICATION INFRASTRUCTURE
-- ==========================================================

-- GroundStation Table
SELECT '=== GROUNDSTATION TABLE ===' AS '';
SELECT gs_id, name, latitude, longitude, country, freq_bands, created_at 
FROM GroundStation;

-- CommLink Table (Communication Links between Satellites and Ground Stations)
SELECT '=== COMMLINK TABLE (First 25) ===' AS '';
SELECT cl.link_id, 
       s.name AS satellite_name, 
       gs.name AS ground_station, 
       cl.downlink_band, cl.uplink_band,
       cl.first_contact, cl.last_contact, cl.contact_count
FROM CommLink cl
JOIN Satellite s ON cl.sat_id = s.sat_id
JOIN GroundStation gs ON cl.gs_id = gs.gs_id
ORDER BY cl.last_contact DESC
LIMIT 25;

-- ==========================================================
-- 7. OPERATIONAL LOGS
-- ==========================================================

-- MaintenanceLog Table (First 20 records)
SELECT '=== MAINTENANCELOG TABLE (First 20) ===' AS '';
SELECT ml.log_id, 
       s.name AS satellite_name, 
       u.name AS performed_by,
       ml.event_date,
       LEFT(ml.description, 40) AS description_preview,
       ml.next_due, ml.severity, ml.created_at
FROM MaintenanceLog ml
JOIN Satellite s ON ml.sat_id = s.sat_id
LEFT JOIN UserAccount u ON ml.performed_by = u.user_id
ORDER BY ml.event_date DESC
LIMIT 20;

-- AuditLog Table (Most Recent 25 Entries)
SELECT '=== AUDITLOG TABLE (Most Recent 25) ===' AS '';
SELECT audit_id, table_name, operation, record_id, 
       performed_by, performed_at, 
       LEFT(note, 50) AS note_preview
FROM AuditLog
ORDER BY performed_at DESC
LIMIT 25;

-- ==========================================================
-- 8. USEFUL VIEWS (Pre-Joined Data)
-- ==========================================================

-- Active Satellites View
SELECT '=== VW_ACTIVE_SATELLITES (First 15) ===' AS '';
SELECT * FROM vw_active_satellites LIMIT 15;

-- Agency Summary View
SELECT '=== VW_AGENCY_SATELLITE_SUMMARY ===' AS '';
SELECT * FROM vw_agency_satellite_summary ORDER BY total_satellites DESC;

-- Ground Station Coverage View
SELECT '=== VW_GROUNDSTATION_COVERAGE ===' AS '';
SELECT * FROM vw_groundstation_coverage ORDER BY satellites_linked DESC;

-- Satellite-Mission Pairing View
SELECT '=== VW_SATELLITE_MISSION_PAIR (First 20) ===' AS '';
SELECT * FROM vw_satellite_mission_pair LIMIT 20;

-- Satellite Full Overview View
SELECT '=== VW_SATELLITE_FULL_OVERVIEW (First 15) ===' AS '';
SELECT sat_id, satellite_name, status, orbit, manufacturer, mission, 
       age_years, maint_events, ground_links
FROM vw_satellite_full_overview 
LIMIT 15;

-- ==========================================================
-- 9. ADVANCED QUERIES FOR REPORT
-- ==========================================================

-- Satellites by Status (Pie Chart Data)
SELECT '=== SATELLITES BY STATUS (For Chart) ===' AS '';
SELECT st.name AS status, COUNT(s.sat_id) AS count
FROM Status st
LEFT JOIN Satellite s ON st.status_id = s.status_id
GROUP BY st.name
ORDER BY count DESC;

-- Satellites by Orbit Type (Bar Chart Data)
SELECT '=== SATELLITES BY ORBIT (For Chart) ===' AS '';
SELECT o.name AS orbit_type, COUNT(s.sat_id) AS count
FROM Orbit o
LEFT JOIN Satellite s ON o.orbit_id = s.orbit_id
GROUP BY o.name
ORDER BY count DESC;

-- Satellites by Manufacturer (Top 10)
SELECT '=== TOP 10 MANUFACTURERS (For Chart) ===' AS '';
SELECT man.name AS manufacturer, COUNT(s.sat_id) AS satellite_count
FROM Manufacturer man
LEFT JOIN Satellite s ON man.manufacturer_id = s.manufacturer_id
GROUP BY man.name
ORDER BY satellite_count DESC
LIMIT 10;

-- Launch Timeline (Satellites per Year)
SELECT '=== LAUNCH TIMELINE (Satellites per Year) ===' AS '';
SELECT YEAR(launch_date) AS year, COUNT(*) AS satellites_launched
FROM Satellite
WHERE launch_date IS NOT NULL
GROUP BY YEAR(launch_date)
ORDER BY year;

-- ==========================================================
-- 10. FUNCTION & PROCEDURE DEMONSTRATIONS
-- ==========================================================

-- Test fn_satellite_age() function
SELECT '=== FUNCTION: fn_satellite_age() DEMO ===' AS '';
SELECT sat_id, name, launch_date, 
       fn_satellite_age(sat_id) AS age_in_years
FROM Satellite
WHERE launch_date IS NOT NULL
ORDER BY age_in_years DESC
LIMIT 10;

-- Test fn_is_active() function
SELECT '=== FUNCTION: fn_is_active() DEMO ===' AS '';
SELECT sat_id, name, 
       st.name AS current_status,
       fn_is_active(sat_id) AS is_active_flag
FROM Satellite s
JOIN Status st ON s.status_id = st.status_id
LIMIT 15;

-- Stored Procedure Result: sp_satellite_summary()
SELECT '=== STORED PROCEDURE: sp_satellite_summary() RESULT ===' AS '';
CALL sp_satellite_summary();

-- ==========================================================
-- 11. COMPLEX QUERY EXAMPLES (For Advanced SQL Section)
-- ==========================================================

-- Subquery: Satellites above average mass
SELECT '=== SATELLITES ABOVE AVERAGE MASS ===' AS '';
SELECT s.name, s.mass_kg, man.name AS manufacturer
FROM Satellite s
JOIN Manufacturer man ON s.manufacturer_id = man.manufacturer_id
WHERE s.mass_kg > (SELECT AVG(mass_kg) FROM Satellite)
ORDER BY s.mass_kg DESC
LIMIT 10;

-- Window Function: Satellite Rankings by Mass
SELECT '=== SATELLITE MASS RANKINGS (Window Function) ===' AS '';
SELECT name, mass_kg, 
       RANK() OVER (ORDER BY mass_kg DESC) AS mass_rank,
       DENSE_RANK() OVER (ORDER BY mass_kg DESC) AS dense_rank
FROM Satellite
WHERE mass_kg IS NOT NULL
LIMIT 15;

-- Self Join: Satellites by Same Manufacturer
SELECT '=== SATELLITE PAIRS (Same Manufacturer - Self Join) ===' AS '';
SELECT s1.name AS satellite_1, s2.name AS satellite_2, 
       man.name AS manufacturer
FROM Satellite s1
JOIN Satellite s2 ON s1.manufacturer_id = s2.manufacturer_id 
                  AND s1.sat_id < s2.sat_id
JOIN Manufacturer man ON s1.manufacturer_id = man.manufacturer_id
LIMIT 10;

-- ==========================================================
-- 12. TRIGGER INFORMATION (Show Existing Triggers)
-- ==========================================================

SELECT '=== TRIGGERS IN DATABASE ===' AS '';
SHOW TRIGGERS FROM satdb;

-- ==========================================================
-- 13. TABLE METADATA (Show Table Structure)
-- ==========================================================

SELECT '=== DATABASE TABLES LIST ===' AS '';
SELECT TABLE_NAME, TABLE_TYPE, ENGINE, TABLE_ROWS, 
       ROUND(DATA_LENGTH/1024/1024, 2) AS data_size_mb,
       CREATE_TIME
FROM information_schema.TABLES
WHERE TABLE_SCHEMA = 'satdb'
ORDER BY TABLE_NAME;

-- ==========================================================
-- 14. FOREIGN KEY RELATIONSHIPS (For ER Diagram Reference)
-- ==========================================================

SELECT '=== FOREIGN KEY RELATIONSHIPS ===' AS '';
SELECT 
    TABLE_NAME,
    COLUMN_NAME,
    CONSTRAINT_NAME,
    REFERENCED_TABLE_NAME,
    REFERENCED_COLUMN_NAME
FROM information_schema.KEY_COLUMN_USAGE
WHERE TABLE_SCHEMA = 'satdb' 
  AND REFERENCED_TABLE_NAME IS NOT NULL
ORDER BY TABLE_NAME, COLUMN_NAME;

-- ==========================================================
-- END OF VISUALIZATION SCRIPT
-- ==========================================================

SELECT '=== SCRIPT COMPLETE! ===' AS '';
SELECT 'All tables and views have been displayed.' AS message;
SELECT 'Take screenshots for your report now.' AS instruction;
