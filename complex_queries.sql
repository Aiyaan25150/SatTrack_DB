-- complex_queries.sql
-- 30 comprehensive queries for Satellite DBMS project
-- Demonstrates joins, aggregation, subqueries, window functions,
-- and interactions with triggers, functions, and procedures.

USE satdb;

-- ==========================================================
-- SECTION 1: BASIC RETRIEVAL QUERIES (1–5)
-- ==========================================================

-- 1. List all satellites with their orbit and current status
SELECT s.name AS Satellite, o.name AS Orbit, st.name AS Status
FROM Satellite s
JOIN Orbit o ON s.orbit_id = o.orbit_id
JOIN Status st ON s.status_id = st.status_id
ORDER BY s.name;

-- 2. Retrieve satellites launched after 2018 with their missions
SELECT s.name AS Satellite, s.launch_date, m.name AS Mission
FROM Satellite s
LEFT JOIN Mission m ON s.mission_id = m.mission_id
WHERE s.launch_date > '2018-01-01'
ORDER BY s.launch_date;

-- 3. Show all satellites currently under maintenance
SELECT s.name, st.name AS Status
FROM Satellite s
JOIN Status st ON s.status_id = st.status_id
WHERE st.name = 'under-maintenance';

-- 4. Display all agencies and the number of satellites they operate
SELECT a.name AS Agency, COUNT(sa.sat_id) AS Operated_Satellites
FROM Agency a
LEFT JOIN SatelliteAgency sa ON a.agency_id = sa.agency_id
GROUP BY a.name
ORDER BY Operated_Satellites DESC;

-- 5. Show all ground stations sorted by total satellites linked
SELECT gs.name, COUNT(cl.sat_id) AS Linked_Satellites
FROM GroundStation gs
LEFT JOIN CommLink cl ON gs.gs_id = cl.gs_id
GROUP BY gs.gs_id
ORDER BY Linked_Satellites DESC;

-- ==========================================================
-- SECTION 2: JOIN OPERATIONS (6–12)
-- ==========================================================

-- 6. INNER JOIN: Satellites with their manufacturer and orbit
SELECT s.name, man.name AS Manufacturer, o.name AS Orbit
FROM Satellite s
INNER JOIN Manufacturer man ON s.manufacturer_id = man.manufacturer_id
INNER JOIN Orbit o ON s.orbit_id = o.orbit_id;

-- 7. LEFT JOIN: Include satellites even if mission info missing
SELECT s.name, m.name AS Mission
FROM Satellite s
LEFT JOIN Mission m ON s.mission_id = m.mission_id
ORDER BY Mission;

-- 8. RIGHT JOIN: All missions and the satellites launched on them
SELECT s.name AS Satellite, m.name AS Mission
FROM Satellite s
RIGHT JOIN Mission m ON s.mission_id = m.mission_id
ORDER BY Mission;

-- 9. SELF JOIN: Pairs of satellites made by same manufacturer
SELECT s1.name AS Sat_A, s2.name AS Sat_B, man.name AS Common_Manufacturer
FROM Satellite s1
JOIN Satellite s2 ON s1.manufacturer_id = s2.manufacturer_id AND s1.sat_id < s2.sat_id
JOIN Manufacturer man ON s1.manufacturer_id = man.manufacturer_id
ORDER BY man.name;

-- 10. CROSS JOIN: All possible orbit–status combinations
SELECT o.name AS Orbit, st.name AS Status
FROM Orbit o
CROSS JOIN Status st
ORDER BY o.name, st.name;

-- 11. NATURAL JOIN: Latest audits with user info
SELECT audit_id, table_name, operation, name AS UserName, performed_at
FROM AuditLog NATURAL JOIN UserAccount
ORDER BY performed_at DESC
LIMIT 10;

-- 12. FULL OUTER JOIN (emulated using UNION)
SELECT s.name AS Satellite, m.name AS Mission
FROM Satellite s LEFT JOIN Mission m ON s.mission_id = m.mission_id
UNION
SELECT s.name, m.name
FROM Satellite s RIGHT JOIN Mission m ON s.mission_id = m.mission_id;

-- ==========================================================
-- SECTION 3: AGGREGATION & GROUPING (13–17)
-- ==========================================================

-- 13. Average mass of satellites per orbit
SELECT o.name AS Orbit, ROUND(AVG(s.mass_kg), 2) AS Avg_Mass_kg
FROM Satellite s
JOIN Orbit o ON s.orbit_id = o.orbit_id
GROUP BY o.name;

-- 14. Count of satellites by status
SELECT st.name AS Status, COUNT(*) AS Count
FROM Satellite s
JOIN Status st ON s.status_id = st.status_id
GROUP BY st.name
ORDER BY Count DESC;

-- 15. Max and min satellite masses per manufacturer
SELECT man.name AS Manufacturer, MAX(s.mass_kg) AS Heaviest, MIN(s.mass_kg) AS Lightest
FROM Satellite s
JOIN Manufacturer man ON s.manufacturer_id = man.manufacturer_id
GROUP BY man.name;

-- 16. Total maintenance operations per severity
SELECT severity, COUNT(*) AS Operations
FROM MaintenanceLog
GROUP BY severity
ORDER BY FIELD(severity, 'high', 'medium', 'low');

-- 17. Average number of ground station links per satellite
SELECT ROUND(AVG(link_count), 2) AS Avg_Links
FROM (
  SELECT s.sat_id, COUNT(cl.link_id) AS link_count
  FROM Satellite s
  LEFT JOIN CommLink cl ON s.sat_id = cl.sat_id
  GROUP BY s.sat_id
) AS counts;

-- ==========================================================
-- SECTION 4: SUBQUERIES & SET OPERATIONS (18–22)
-- ==========================================================

-- 18. Satellites heavier than average mass
SELECT s.name, s.mass_kg
FROM Satellite s
WHERE s.mass_kg > (SELECT AVG(mass_kg) FROM Satellite)
ORDER BY s.mass_kg DESC;

-- 19. Agencies operating satellites in GEO orbit
SELECT DISTINCT a.name
FROM Agency a
JOIN SatelliteAgency sa ON a.agency_id = sa.agency_id
WHERE sa.sat_id IN (
  SELECT sat_id FROM Satellite WHERE orbit_id = (SELECT orbit_id FROM Orbit WHERE name='GEO')
);

-- 20. Satellites without communication links
SELECT s.name
FROM Satellite s
WHERE s.sat_id NOT IN (SELECT sat_id FROM CommLink);

-- 21. Missions that launched satellites heavier than 2000 kg
SELECT DISTINCT m.name AS Mission
FROM Mission m
WHERE EXISTS (
  SELECT 1 FROM Satellite s WHERE s.mission_id = m.mission_id AND s.mass_kg > 2000
);

-- 22. INTERSECT emulation (satellites active and maintained)
SELECT s.name FROM Satellite s
JOIN Status st ON s.status_id = st.status_id AND st.name='active'
WHERE s.sat_id IN (SELECT sat_id FROM MaintenanceLog)
ORDER BY s.name;

-- ==========================================================
-- SECTION 5: WINDOW FUNCTIONS (23–25)
-- ==========================================================

-- 23. Rank satellites by launch date (newest first)
SELECT s.name, s.launch_date,
       RANK() OVER (ORDER BY s.launch_date DESC) AS Launch_Rank
FROM Satellite s;

-- 24. Running count of maintenance logs by date
SELECT event_date, COUNT(*) AS Logs_On_Date,
       SUM(COUNT(*)) OVER (ORDER BY event_date) AS Cumulative_Logs
FROM MaintenanceLog
GROUP BY event_date;

-- 25. Dense rank of manufacturers by total satellites built
SELECT man.name AS Manufacturer,
       COUNT(s.sat_id) AS Satellite_Count,
       DENSE_RANK() OVER (ORDER BY COUNT(s.sat_id) DESC) AS Manufacturer_Rank
FROM Manufacturer man
LEFT JOIN Satellite s ON man.manufacturer_id = s.manufacturer_id
GROUP BY man.name;

-- ==========================================================
-- SECTION 6: PROCEDURE, FUNCTION, AND TRIGGER DEMOS (26–30)
-- ==========================================================

-- 26. CALL: Add a new satellite via stored procedure
CALL sp_add_satellite(
  'DemoSat-1', 999001, 1, 800, '2025-01-01',
  (SELECT status_id FROM Status WHERE name='active' LIMIT 1),
  (SELECT orbit_id FROM Orbit WHERE name='LEO' LIMIT 1),
  NULL, 'Test communication demo', 1
);

-- 27. CALL: Record maintenance (activates maintenance trigger)
CALL sp_record_maintenance(
  (SELECT sat_id FROM Satellite WHERE name='DemoSat-1' LIMIT 1),
  1, NOW(), 'Test high-severity maintenance',
  DATE_ADD(NOW(), INTERVAL 180 DAY), 'high'
);

-- 28. CALL: Transfer ownership between agencies
CALL sp_transfer_ownership(
  (SELECT sat_id FROM Satellite WHERE name='DemoSat-1' LIMIT 1),
  1, 2
);

-- 29. CALL: Show dashboard summary
CALL sp_satellite_summary();

-- 30. Demonstrate trigger logs (AuditLog entries)
SELECT * FROM vw_recent_activity LIMIT 20;

-- End of complex_queries.sql
