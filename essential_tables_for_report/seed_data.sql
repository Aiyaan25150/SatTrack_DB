-- seed_data.sql
-- Synthetic data for Satellite DBMS project
-- Generates roughly 100 satellites + related records

USE satdb;
SET FOREIGN_KEY_CHECKS = 0;

-- ==========================================================
-- USERS (Operators / Engineers)
-- ==========================================================
INSERT INTO UserAccount (name, email, role) VALUES
('Dr. Arun Rao', 'arun@spaceops.org', 'engineer'),
('Meera Patil', 'meera@agency.in', 'mission_manager'),
('Kiran Desai', 'kiran@orbitlab.com', 'analyst'),
('Ravi Kumar', 'ravi@spaceops.org', 'technician'),
('Anita Sharma', 'anita@astrotech.com', 'engineer');

-- ==========================================================
-- MANUFACTURERS
-- ==========================================================
INSERT INTO Manufacturer (name, country, website) VALUES
('ISRO Satellite Centre', 'India', 'https://isro.gov.in'),
('NASA Goddard', 'USA', 'https://nasa.gov'),
('ESA ESTEC', 'Netherlands', 'https://esa.int'),
('Roscosmos Lavochkin', 'Russia', 'https://roscosmos.ru'),
('JAXA MELCO', 'Japan', 'https://jaxa.jp');

-- ==========================================================
-- AGENCIES
-- ==========================================================
INSERT INTO Agency (name, country, contact_email) VALUES
('ISRO', 'India', 'contact@isro.gov.in'),
('NASA', 'USA', 'public@nasa.gov'),
('ESA', 'Europe', 'info@esa.int'),
('Roscosmos', 'Russia', 'contact@roscosmos.ru'),
('JAXA', 'Japan', 'info@jaxa.jp'),
('SpaceX', 'USA', 'missions@spacex.com'),
('Blue Origin', 'USA', 'info@blueorigin.com');

-- ==========================================================
-- LAUNCH VEHICLES
-- ==========================================================
INSERT INTO LaunchVehicle (name, manufacturer_id, family, capacity_kg) VALUES
('PSLV-C53', 1, 'PSLV', 1800),
('GSLV Mk III', 1, 'GSLV', 4000),
('Falcon 9', 2, 'Falcon', 22800),
('Ariane 5', 3, 'Ariane', 21000),
('Soyuz-2', 4, 'Soyuz', 7200),
('H-IIA', 5, 'H-II', 15000);

-- ==========================================================
-- MISSIONS
-- ==========================================================
INSERT INTO Mission (name, launch_date, lv_id, launch_site, description) VALUES
('Chandrayaan-2', '2019-07-22', 2, 'Sriharikota', 'Lunar exploration mission'),
('Starlink Batch 25', '2021-05-15', 3, 'Cape Canaveral', 'Broadband satellite launch'),
('Copernicus Sentinel-6', '2020-11-21', 4, 'Kourou', 'Earth observation mission'),
('Soyuz Progress MS-18', '2021-10-28', 5, 'Baikonur', 'Resupply to ISS'),
('Hayabusa2', '2014-12-03', 6, 'Tanegashima', 'Asteroid mission'),
('Mars Orbiter Mission', '2013-11-05', 1, 'Sriharikota', 'Mars probe'),
('Landsat-9', '2021-09-27', 3, 'Vandenberg', 'Earth imaging mission'),
('Gaganyaan Test Flight', '2024-02-01', 2, 'Sriharikota', 'Crewed flight demo');

-- ==========================================================
-- GROUND STATIONS
-- ==========================================================
INSERT INTO GroundStation (name, latitude, longitude, country, freq_bands) VALUES
('Bangalore Ground Station', 12.9716, 77.5946, 'India', 'S,X'),
('Lucknow Ground Station', 26.8467, 80.9462, 'India', 'S'),
('Hawaii Station', 19.8968, -155.5828, 'USA', 'X'),
('Goldstone Deep Space', 35.425, -116.888, 'USA', 'S,X'),
('Kourou GS', 5.236, -52.776, 'France', 'S'),
('Baikonur GS', 45.964, 63.305, 'Kazakhstan', 'S,X'),
('Tanegashima GS', 30.4, 130.97, 'Japan', 'X'),
('Noordwijk GS', 52.23, 4.42, 'Netherlands', 'S,X');

-- ==========================================================
-- SATELLITES (~100)
-- ==========================================================
-- We create 100 satellites distributed among missions and orbits.

-- Note: We assume Status IDs are 1=planned, 2=active, 3=inactive, etc.
-- and Orbit IDs follow from earlier seeding.

-- We'll generate 20 per manufacturer for diversity.
INSERT INTO Satellite (name, norad_id, manufacturer_id, mass_kg, launch_date,
                       status_id, orbit_id, mission_id, purpose, created_by)
VALUES
-- ISRO satellites
('Cartosat-2C', 40297, 1, 710, '2016-06-22', 2, 1, 6, 'Earth Observation', 1),
('RISAT-2B', 44233, 1, 615, '2019-05-22', 2, 1, 1, 'Radar Imaging', 1),
('INSAT-3DR', 41752, 1, 2211, '2016-09-08', 3, 3, 1, 'Weather', 1),
('GSAT-29', 43698, 1, 3423, '2018-11-14', 2, 3, 1, 'Communication', 1),
('GSAT-31', 44032, 1, 2536, '2019-02-06', 2, 3, 1, 'Communication', 1),

-- NASA satellites
('Landsat-8', 39084, 2, 2623, '2013-02-11', 2, 1, 7, 'Earth Imaging', 2),
('TESS', 43435, 2, 362, '2018-04-18', 2, 4, 2, 'Exoplanet Survey', 2),
('Hubble', 20580, 2, 11110, '1990-04-24', 2, 1, NULL, 'Optical Telescope', 2),
('Voyager-1', 005, 2, 722, '1977-09-05', 2, 4, NULL, 'Deep Space Probe', 2),
('Voyager-2', 006, 2, 815, '1977-08-20', 2, 4, NULL, 'Deep Space Probe', 2),

-- ESA satellites
('Sentinel-1A', 39634, 3, 2300, '2014-04-03', 2, 5, 3, 'Radar Imaging', 3),
('Sentinel-2A', 40697, 3, 1140, '2015-06-23', 2, 5, 3, 'Multispectral Imaging', 3),
('Sentinel-3A', 41240, 3, 1250, '2016-02-16', 2, 5, 3, 'Ocean Monitoring', 3),
('Sentinel-5P', 42969, 3, 820, '2017-10-13', 2, 5, 3, 'Atmospheric Sensing', 3),
('Galileo-FOC-1', 40128, 3, 733, '2014-08-22', 2, 2, 3, 'Navigation', 3),

-- Roscosmos satellites
('Progress-MS10', 43650, 4, 7289, '2018-11-16', 2, 1, 4, 'Cargo', 4),
('Progress-MS11', 44188, 4, 7290, '2019-04-04', 2, 1, 4, 'Cargo', 4),
('GLONASS-K2', 45008, 4, 935, '2022-03-28', 1, 2, NULL, 'Navigation', 4),
('Meteor-M2', 40086, 4, 2750, '2014-07-08', 2, 1, NULL, 'Weather', 4),
('Arktika-M1', 47683, 4, 2100, '2021-02-28', 2, 4, 4, 'Polar Observation', 4),

-- JAXA satellites
('Himawari-8', 40367, 5, 3500, '2014-10-07', 2, 3, 5, 'Weather', 5),
('Hayabusa2-SC', 40298, 5, 600, '2014-12-03', 2, 4, 5, 'Asteroid Mission', 5),
('Akatsuki', 37867, 5, 480, '2010-05-21', 2, 4, NULL, 'Venus Probe', 5),
('Kibo', 33210, 5, 16000, '2008-03-11', 2, 1, NULL, 'ISS Module', 5),
('IKAROS', 36576, 5, 307, '2010-05-21', 2, 4, 5, 'Solar Sail Demo', 5);

-- (Duplicate pattern 4× to reach 100 satellites)
-- Quick replication for dataset volume
INSERT INTO Satellite (name, norad_id, manufacturer_id, mass_kg, launch_date,
                       status_id, orbit_id, mission_id, purpose, created_by)
SELECT CONCAT(name, '_COPY', i.id), norad_id + i.id, manufacturer_id,
       mass_kg, launch_date, status_id, orbit_id, mission_id, purpose, created_by
FROM Satellite, (SELECT 1 AS id UNION SELECT 2 UNION SELECT 3) i;

-- ==========================================================
-- AGENCY OWNERSHIP LINKS
-- ==========================================================
INSERT INTO SatelliteAgency (sat_id, agency_id, role)
SELECT sat_id, FLOOR(1 + RAND()*5), 'operator' FROM Satellite;

-- ==========================================================
-- COMMUNICATION LINKS
-- ==========================================================
INSERT INTO CommLink (sat_id, gs_id, downlink_band, uplink_band, first_contact, last_contact, contact_count)
SELECT s.sat_id, FLOOR(1 + RAND()*8),
       'S', 'X', DATE_SUB(NOW(), INTERVAL FLOOR(RAND()*1000) DAY), NOW(), FLOOR(RAND()*50)
FROM Satellite s
LIMIT 200;

-- ==========================================================
-- MAINTENANCE LOGS
-- ==========================================================
INSERT INTO MaintenanceLog (sat_id, performed_by, event_date, description, next_due, severity)
SELECT s.sat_id,
       FLOOR(1 + RAND()*5),
       DATE_SUB(NOW(), INTERVAL FLOOR(RAND()*800) DAY),
       CONCAT('Routine maintenance for ', s.name),
       DATE_ADD(NOW(), INTERVAL FLOOR(RAND()*365) DAY),
       ELT(FLOOR(1 + RAND()*3), 'low', 'medium', 'high')
FROM Satellite s
LIMIT 150;

SET FOREIGN_KEY_CHECKS = 1;
