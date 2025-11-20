-- views.sql
-- Satellite DBMS project views
-- Demonstrates INNER, LEFT, RIGHT, SELF, CROSS, and NATURAL joins
-- plus aggregations and custom functions.

USE satdb;

-- ==========================================================
-- 1. View: vw_active_satellites
--    Uses INNER and LEFT joins (standard relational demo)
-- ==========================================================

DROP VIEW IF EXISTS vw_active_satellites;
CREATE VIEW vw_active_satellites AS
SELECT
    s.sat_id,
    s.name AS satellite_name,
    man.name AS manufacturer,
    o.name AS orbit_type,
    m.name AS mission_name,
    st.name AS status,
    fn_satellite_age(s.sat_id) AS age_years
FROM Satellite s
INNER JOIN Status st           ON s.status_id = st.status_id
LEFT JOIN Manufacturer man     ON s.manufacturer_id = man.manufacturer_id
LEFT JOIN Orbit o              ON s.orbit_id = o.orbit_id
LEFT JOIN Mission m            ON s.mission_id = m.mission_id
WHERE st.name = 'active'
ORDER BY s.launch_date DESC;

-- ==========================================================
-- 2. View: vw_agency_satellite_summary
--    RIGHT JOIN + GROUP BY to count satellites per agency
-- ==========================================================

DROP VIEW IF EXISTS vw_agency_satellite_summary;
CREATE VIEW vw_agency_satellite_summary AS
SELECT
    a.agency_id,
    a.name AS agency_name,
    a.country,
    COUNT(sa.sat_id) AS total_satellites,
    SUM(fn_is_active(sa.sat_id)) AS active_satellites
FROM SatelliteAgency sa
RIGHT JOIN Agency a ON sa.agency_id = a.agency_id
GROUP BY a.agency_id, a.name, a.country
ORDER BY total_satellites DESC;

-- ==========================================================
-- 3. View: vw_satellite_cobuilders
--    SELF JOIN example:
--    Finds pairs of satellites built by the same manufacturer
-- ==========================================================

DROP VIEW IF EXISTS vw_satellite_cobuilders;
CREATE VIEW vw_satellite_cobuilders AS
SELECT
    s1.name AS satellite_a,
    s2.name AS satellite_b,
    man.name AS common_manufacturer
FROM Satellite s1
JOIN Satellite s2
     ON s1.manufacturer_id = s2.manufacturer_id
     AND s1.sat_id < s2.sat_id
JOIN Manufacturer man
     ON s1.manufacturer_id = man.manufacturer_id
ORDER BY man.name;

-- ==========================================================
-- 4. View: vw_orbit_mission_matrix
--    CROSS JOIN example:
--    Generates all possible Orbit–Mission combinations
--    (useful for planning or demonstrating Cartesian products)
-- ==========================================================

DROP VIEW IF EXISTS vw_orbit_mission_matrix;
CREATE VIEW vw_orbit_mission_matrix AS
SELECT
    o.name AS orbit_type,
    m.name AS mission_name,
    CONCAT(o.name, ' x ', m.name) AS possible_pair
FROM Orbit o
CROSS JOIN Mission m
ORDER BY o.name, m.name;

-- ==========================================================
-- 5. View: vw_groundstation_coverage
--    Demonstrates LEFT JOIN + HAVING + COUNT
-- ==========================================================

DROP VIEW IF EXISTS vw_groundstation_coverage;
CREATE VIEW vw_groundstation_coverage AS
SELECT
    gs.gs_id,
    gs.name AS ground_station,
    COUNT(DISTINCT cl.sat_id) AS satellites_linked,
    MAX(cl.last_contact) AS last_contact
FROM GroundStation gs
LEFT JOIN CommLink cl ON gs.gs_id = cl.gs_id
GROUP BY gs.gs_id, gs.name
HAVING satellites_linked >= 0
ORDER BY satellites_linked DESC;

-- ==========================================================
-- 6. View: vw_satellite_full_overview
--    Demonstrates RIGHT JOIN, nested subqueries, and functions
-- ==========================================================

DROP VIEW IF EXISTS vw_satellite_full_overview;
CREATE VIEW vw_satellite_full_overview AS
SELECT
    s.sat_id,
    s.name AS satellite_name,
    st.name AS status,
    o.name AS orbit,
    man.name AS manufacturer,
    m.name AS mission,
    fn_satellite_age(s.sat_id) AS age_years,
    (SELECT COUNT(*) FROM MaintenanceLog ml WHERE ml.sat_id = s.sat_id) AS maint_events,
    (SELECT COUNT(*) FROM CommLink cl WHERE cl.sat_id = s.sat_id) AS ground_links
FROM Mission m
RIGHT JOIN Satellite s ON m.mission_id = s.mission_id
LEFT JOIN Status st ON s.status_id = st.status_id
LEFT JOIN Orbit o ON s.orbit_id = o.orbit_id
LEFT JOIN Manufacturer man ON s.manufacturer_id = man.manufacturer_id
ORDER BY s.launch_date DESC;

-- ==========================================================
-- 7. View: vw_recent_activity
--    NATURAL JOIN + ORDER BY LIMIT (uses triggers' data)
-- ==========================================================

DROP VIEW IF EXISTS vw_recent_activity;
CREATE VIEW vw_recent_activity AS
SELECT
    audit_id,
    table_name,
    operation,
    record_id,
    performed_by,
    performed_at,
    note
FROM AuditLog
NATURAL JOIN UserAccount
ORDER BY performed_at DESC
LIMIT 100;

-- ==========================================================
-- 8. View: vw_satellite_mission_pair
--    Demonstrates FULL OUTER JOIN behavior using UNION
-- ==========================================================

DROP VIEW IF EXISTS vw_satellite_mission_pair;
CREATE VIEW vw_satellite_mission_pair AS
(
    SELECT
        s.sat_id AS satellite_id,
        s.name AS satellite_name,
        m.mission_id,
        m.name AS mission_name
    FROM Satellite s
    LEFT JOIN Mission m ON s.mission_id = m.mission_id
)
UNION
(
    SELECT
        s.sat_id AS satellite_id,
        s.name AS satellite_name,
        m.mission_id,
        m.name AS mission_name
    FROM Satellite s
    RIGHT JOIN Mission m ON s.mission_id = m.mission_id
)
ORDER BY mission_name;

-- End of views.sql
