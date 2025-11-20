-- insert_satellites_clean.sql
-- Adds 73 more satellites to reach 100+ total satellites
-- This file contains only unique NORAD IDs that don't conflict with existing data

USE satdb;

INSERT INTO Satellite (name, norad_id, manufacturer_id, mass_kg, launch_date, status_id, orbit_id, mission_id, purpose, created_by)
VALUES
-- Communication Satellites
('Intelsat-40', 45736, 2, 6800, '2019-08-06', 2, 3, NULL, 'Commercial Communications', 1),
('SES-17', 49055, 3, 6411, '2021-10-23', 2, 3, NULL, 'Broadband Services', 1),
('Eutelsat-5WB', 38652, 3, 5800, '2012-10-02', 2, 3, NULL, 'Video Broadcasting', 1),
('Thaicom-8', 41744, 2, 3200, '2016-05-27', 2, 3, NULL, 'DTH Television', 2),
('Turksat-5A', 47926, 3, 3500, '2021-01-08', 2, 3, NULL, 'Communication', 2),
('Arabsat-6A', 44186, 2, 6495, '2019-04-11', 2, 3, NULL, 'TV and Internet', 1),
('Telstar-18V', 43611, 2, 7000, '2018-09-10', 2, 3, NULL, 'Commercial Comms', 2),
('AsiaSat-9', 42947, 3, 4200, '2017-09-28', 2, 3, NULL, 'Broadcasting', 1),
('Hispasat-30W-6', 42949, 3, 6092, '2018-03-06', 2, 3, NULL, 'TV Distribution', 1),
('Yamal-601', 46326, 4, 5200, '2020-05-30', 2, 3, NULL, 'Fixed Communications', 4),

-- Earth Observation Satellites
('WorldView-3', 40115, 2, 2800, '2014-08-13', 2, 1, NULL, 'High-Resolution Imaging', 2),
('GeoEye-1', 33331, 2, 1955, '2008-09-06', 2, 1, NULL, 'Commercial Imaging', 2),
('Pleiades-1A', 38012, 3, 970, '2011-12-17', 2, 5, NULL, 'Earth Observation', 3),
('Pleiades-1B', 38752, 3, 970, '2012-12-02', 2, 5, NULL, 'Earth Observation', 3),
('SPOT-7', 40053, 3, 712, '2014-06-30', 2, 5, NULL, 'Multispectral Imaging', 3),
('TerraSAR-X', 31698, 3, 1340, '2007-06-15', 2, 1, NULL, 'Radar Imaging', 3),
('TanDEM-X', 36605, 3, 1350, '2010-06-21', 2, 1, NULL, 'Terrain Mapping', 3),
('Cartosat-3', 44804, 1, 1625, '2019-11-27', 2, 1, NULL, 'Earth Mapping', 1),
('KOMPSAT-3A', 41506, 2, 1100, '2015-03-25', 2, 5, NULL, 'Optical Imaging', 2),
('RapidEye-1', 33313, 3, 156, '2008-08-29', 3, 1, NULL, 'Agricultural Monitoring', 3),

-- Weather Satellites
('GOES-16', 41866, 2, 5192, '2016-11-19', 2, 3, NULL, 'Weather Monitoring', 2),
('GOES-17', 43226, 2, 5192, '2018-03-01', 2, 3, NULL, 'Weather Monitoring', 2),
('NOAA-20', 43013, 2, 2180, '2017-11-18', 2, 5, NULL, 'Environmental Monitoring', 2),
('MetOp-C', 43689, 3, 4085, '2018-11-07', 2, 5, NULL, 'Meteorology', 3),
('FY-4A', 41882, 1, 5400, '2016-12-11', 2, 3, NULL, 'Weather Forecasting', 1),
('Elektro-L3', 44692, 4, 1620, '2019-12-24', 2, 3, NULL, 'Weather Imaging', 4),

-- Navigation Satellites
('GPS-III-1', 43873, 2, 3880, '2018-12-23', 2, 2, NULL, 'Navigation', 2),
('GPS-III-2', 44506, 2, 3880, '2019-08-22', 2, 2, NULL, 'Navigation', 2),
('GPS-III-3', 45854, 2, 3880, '2020-06-30', 2, 2, NULL, 'Navigation', 2),
('Galileo-FOC-13', 43055, 3, 733, '2017-12-12', 2, 2, NULL, 'Navigation', 3),
('Galileo-FOC-14', 43056, 3, 733, '2017-12-12', 2, 2, NULL, 'Navigation', 3),
('BeiDou-3-M10', 43622, 1, 1014, '2018-09-19', 2, 2, NULL, 'Navigation', 1),
('BeiDou-3-M15', 44337, 1, 1014, '2019-05-17', 2, 2, NULL, 'Navigation', 1),
('QZSS-1', 37158, 5, 4000, '2010-09-11', 2, 3, NULL, 'Regional Navigation', 5),

-- Scientific Satellites
('Chandra', 25867, 2, 4790, '1999-07-23', 2, 4, NULL, 'X-ray Observatory', 2),
('Spitzer', 27871, 2, 950, '2003-08-25', 3, 4, NULL, 'Infrared Telescope', 2),
('Kepler', 34380, 2, 1039, '2009-03-07', 3, 4, NULL, 'Exoplanet Hunter', 2),
('NuSTAR', 38358, 2, 350, '2012-06-13', 2, 1, NULL, 'X-ray Telescope', 2),
('SWIFT', 28485, 2, 1470, '2004-11-20', 2, 1, NULL, 'Gamma-ray Burst', 2),
('Fermi', 33053, 2, 4303, '2008-06-11', 2, 1, NULL, 'Gamma-ray Observatory', 2),
('XMM-Newton', 25989, 3, 3800, '1999-12-10', 2, 4, NULL, 'X-ray Observatory', 3),
('Gaia', 39479, 3, 2029, '2013-12-19', 2, 4, NULL, 'Stellar Mapping', 3),
('SOHO', 23726, 3, 1850, '1995-12-02', 2, 4, NULL, 'Solar Observatory', 3),
('Hinode', 29479, 5, 875, '2006-09-23', 2, 1, NULL, 'Solar Observation', 5),

-- Small Satellites & CubeSats
('PlanetScope-1', 44878, 2, 5, '2020-01-17', 2, 1, NULL, 'Earth Imaging', 1),
('PlanetScope-2', 44879, 2, 5, '2020-01-17', 2, 1, NULL, 'Earth Imaging', 1),
('Flock-4P-1', 44881, 2, 5, '2020-01-17', 2, 1, NULL, 'Imaging Constellation', 2),
('Flock-4P-2', 44882, 2, 5, '2020-01-17', 2, 1, NULL, 'Imaging Constellation', 2),
('Lemur-2-1', 43114, 2, 5, '2017-12-23', 2, 1, NULL, 'IoT Communications', 1),
('Lemur-2-2', 43115, 2, 5, '2017-12-23', 2, 1, NULL, 'IoT Communications', 1),
('Spire-91', 44426, 2, 5, '2019-07-05', 2, 1, NULL, 'Weather Data', 2),
('Spire-92', 44427, 2, 5, '2019-07-05', 2, 1, NULL, 'Weather Data', 2),

-- Telecommunications
('Iridium-NEXT-1', 41917, 2, 860, '2017-01-14', 2, 1, NULL, 'Mobile Communications', 2),
('Iridium-NEXT-2', 41918, 2, 860, '2017-01-14', 2, 1, NULL, 'Mobile Communications', 2),
('Iridium-NEXT-10', 42803, 2, 860, '2017-06-25', 2, 1, NULL, 'Mobile Communications', 2),
('Globalstar-M078', 40945, 2, 700, '2013-02-06', 2, 1, NULL, 'Mobile Comms', 2),
('O3b-FM17', 42817, 3, 700, '2018-03-09', 2, 2, NULL, 'Internet Services', 3),
('O3b-FM18', 42818, 3, 700, '2018-03-09', 2, 2, NULL, 'Internet Services', 3),

-- Technology Demonstration
('TechDemoSat-1', 40076, 3, 158, '2014-07-08', 2, 1, NULL, 'Tech Demo', 3),
('RemoveDebris', 43510, 3, 100, '2018-04-02', 2, 1, NULL, 'Debris Removal Demo', 3),
('LightSail-2', 44420, 2, 5, '2019-06-25', 2, 1, NULL, 'Solar Sail Test', 2),
('PRISMA', 35685, 3, 145, '2010-06-15', 3, 1, NULL, 'Formation Flying', 3),

-- Military/Defense (Changed 44481 to 45257 to avoid duplicate)
('USA-290', 45257, 2, 5000, '2019-12-07', 2, 3, NULL, 'Military Communications', 2),
('USA-298', 45919, 2, 2200, '2020-07-15', 2, 1, NULL, 'Reconnaissance', 2),
('USA-312', 48939, 2, 3000, '2021-09-27', 2, 1, NULL, 'Intelligence', 2),
('Kondor-E1', 46265, 4, 1000, '2020-05-27', 2, 1, NULL, 'Radar Reconnaissance', 4),

-- Recent Satellites
('Starlink-1007', 44713, 2, 260, '2019-11-11', 2, 1, NULL, 'Broadband Internet', 2),
('Starlink-1008', 44714, 2, 260, '2019-11-11', 2, 1, NULL, 'Broadband Internet', 2),
('Starlink-1019', 44715, 2, 260, '2019-11-11', 2, 1, NULL, 'Broadband Internet', 2),
('OneWeb-0001', 44053, 3, 147, '2019-02-27', 2, 1, NULL, 'Global Internet', 3),
('OneWeb-0002', 44054, 3, 147, '2019-02-27', 2, 1, NULL, 'Global Internet', 3),
('Amazonia-1', 47699, 1, 640, '2021-02-28', 2, 5, NULL, 'Amazon Monitoring', 1),
('EOS-03', 49032, 1, 2268, '2021-08-12', 1, 3, NULL, 'Earth Observation', 1);

-- Insert satellite-agency relationships for new satellites
INSERT INTO SatelliteAgency (sat_id, agency_id, role)
SELECT s.sat_id, 
       CASE 
         WHEN s.manufacturer_id = 1 THEN 1
         WHEN s.manufacturer_id = 2 THEN 2
         WHEN s.manufacturer_id = 3 THEN 3
         WHEN s.manufacturer_id = 4 THEN 4
         WHEN s.manufacturer_id = 5 THEN 5
         ELSE 1
       END,
       'operator'
FROM Satellite s
WHERE s.sat_id > 27
  AND NOT EXISTS (
    SELECT 1 FROM SatelliteAgency sa 
    WHERE sa.sat_id = s.sat_id
  );

-- Verify the count
SELECT COUNT(*) AS total_satellites FROM Satellite;
