-- add_comm_links.sql
-- Adds ground stations and communication links to the database
-- Run this in MySQL Workbench

USE satdb;

-- ==========================================================
-- ADD GROUND STATIONS (if not already present)
-- ==========================================================
INSERT IGNORE INTO GroundStation (name, latitude, longitude) VALUES
('Bangalore Ground Station', 12.9716, 77.5946),
('Lucknow Ground Station', 26.8467, 80.9462),
('Hawaii Tracking Station', 19.8968, -155.5828),
('Goldstone Deep Space Network', 35.425, -116.888),
('Kourou Ground Station', 5.236, -52.776),
('Baikonur Ground Station', 45.964, 63.305),
('Tanegashima Ground Station', 30.4, 130.97),
('Noordwijk Ground Station', 52.23, 4.42);

-- ==========================================================
-- ADD COMMUNICATION LINKS
-- Link first 30 satellites to random ground stations
-- ==========================================================
INSERT INTO CommLink (sat_id, gs_id, downlink_band, uplink_band, first_contact, last_contact, contact_count)
SELECT 
    s.sat_id,
    (s.sat_id % 8) + 1 AS gs_id,  -- Distribute satellites across 8 ground stations
    'S' AS downlink_band,
    'X' AS uplink_band,
    DATE_SUB(NOW(), INTERVAL (s.sat_id % 60) DAY) AS first_contact,
    DATE_SUB(NOW(), INTERVAL (s.sat_id % 30) DAY) AS last_contact,
    10 + (s.sat_id % 40) AS contact_count
FROM Satellite s
WHERE s.sat_id <= 30
ON DUPLICATE KEY UPDATE contact_count = VALUES(contact_count);

-- Add some additional links for satellites with multiple ground stations
INSERT INTO CommLink (sat_id, gs_id, downlink_band, uplink_band, first_contact, last_contact, contact_count)
SELECT 
    s.sat_id,
    ((s.sat_id + 3) % 8) + 1 AS gs_id,  -- Different ground station
    'X' AS downlink_band,
    'Ka' AS uplink_band,
    DATE_SUB(NOW(), INTERVAL (s.sat_id % 45) DAY) AS first_contact,
    DATE_SUB(NOW(), INTERVAL (s.sat_id % 15) DAY) AS last_contact,
    5 + (s.sat_id % 20) AS contact_count
FROM Satellite s
WHERE s.sat_id BETWEEN 10 AND 20
ON DUPLICATE KEY UPDATE contact_count = VALUES(contact_count);

-- Verify the additions
SELECT 'Ground Stations Added:' AS Status, COUNT(*) AS Count FROM GroundStation;
SELECT 'Communication Links Added:' AS Status, COUNT(*) AS Count FROM CommLink;

-- Show sample links
SELECT 
    cl.link_id,
    s.name AS Satellite,
    gs.name AS GroundStation,
    cl.downlink_band,
    cl.uplink_band,
    cl.first_contact,
    cl.last_contact,
    cl.contact_count
FROM CommLink cl
JOIN Satellite s ON cl.sat_id = s.sat_id
JOIN GroundStation gs ON cl.gs_id = gs.gs_id
LIMIT 10;
