import mysql.connector

# Connect to database
conn = mysql.connector.connect(
    host="localhost",
    user="root",
    password="root123",
    database="satdb",
    ssl_disabled=True
)

cursor = conn.cursor()

# Get existing NORAD IDs
cursor.execute("SELECT norad_id FROM satellite WHERE norad_id IS NOT NULL")
existing_norads = {row[0] for row in cursor.fetchall()}
print(f"Existing NORAD IDs: {sorted(existing_norads)}")

# New satellites with unique NORAD IDs
satellites = [
    # Communication Satellites
    ('Intelsat-40', 45736, 2, 6800, '2019-08-06', 2, 3, None, 'Commercial Communications'),
    ('SES-17', 49055, 3, 6411, '2021-10-23', 2, 3, None, 'Broadband Services'),
    ('Eutelsat-5WB', 38652, 3, 5800, '2012-10-02', 2, 3, None, 'Video Broadcasting'),
    ('Thaicom-8', 41744, 2, 3200, '2016-05-27', 2, 3, None, 'DTH Television'),
    ('Turksat-5A', 47926, 3, 3500, '2021-01-08', 2, 3, None, 'Communication'),
    ('Arabsat-6A', 44186, 2, 6495, '2019-04-11', 2, 3, None, 'TV and Internet'),
    ('Telstar-18V', 43611, 2, 7000, '2018-09-10', 2, 3, None, 'Commercial Comms'),
    ('AsiaSat-9', 42947, 3, 4200, '2017-09-28', 2, 3, None, 'Broadcasting'),
    ('Hispasat-30W-6', 42949, 3, 6092, '2018-03-06', 2, 3, None, 'TV Distribution'),
    ('Yamal-601', 46326, 4, 5200, '2020-05-30', 2, 3, None, 'Fixed Communications'),
    
    # Earth Observation
    ('WorldView-3', 40115, 2, 2800, '2014-08-13', 2, 1, None, 'High-Resolution Imaging'),
    ('GeoEye-1', 33331, 2, 1955, '2008-09-06', 2, 1, None, 'Commercial Imaging'),
    ('Pleiades-1A', 38012, 3, 970, '2011-12-17', 2, 5, None, 'Earth Observation'),
    ('Pleiades-1B', 38752, 3, 970, '2012-12-02', 2, 5, None, 'Earth Observation'),
    ('SPOT-7', 40053, 3, 712, '2014-06-30', 2, 5, None, 'Multispectral Imaging'),
    ('TerraSAR-X', 31698, 3, 1340, '2007-06-15', 2, 1, None, 'Radar Imaging'),
    ('TanDEM-X', 36605, 3, 1350, '2010-06-21', 2, 1, None, 'Terrain Mapping'),
    ('Cartosat-3', 44804, 1, 1625, '2019-11-27', 2, 1, None, 'Earth Mapping'),
    ('KOMPSAT-3A', 41506, 2, 1100, '2015-03-25', 2, 5, None, 'Optical Imaging'),
    ('RapidEye-1', 33313, 3, 156, '2008-08-29', 3, 1, None, 'Agricultural Monitoring'),
    
    # Weather Satellites
    ('GOES-16', 41866, 2, 5192, '2016-11-19', 2, 3, None, 'Weather Monitoring'),
    ('GOES-17', 43226, 2, 5192, '2018-03-01', 2, 3, None, 'Weather Monitoring'),
    ('NOAA-20', 43013, 2, 2180, '2017-11-18', 2, 5, None, 'Environmental Monitoring'),
    ('MetOp-C', 43689, 3, 4085, '2018-11-07', 2, 5, None, 'Meteorology'),
    ('FY-4A', 41882, 1, 5400, '2016-12-11', 2, 3, None, 'Weather Forecasting'),
    ('Elektro-L3', 44692, 4, 1620, '2019-12-24', 2, 3, None, 'Weather Imaging'),
    
    # Navigation Satellites
    ('GPS-III-1', 43873, 2, 3880, '2018-12-23', 2, 2, None, 'Navigation'),
    ('GPS-III-2', 44506, 2, 3880, '2019-08-22', 2, 2, None, 'Navigation'),
    ('GPS-III-3', 45854, 2, 3880, '2020-06-30', 2, 2, None, 'Navigation'),
    ('Galileo-FOC-13', 43055, 3, 733, '2017-12-12', 2, 2, None, 'Navigation'),
    ('Galileo-FOC-14', 43056, 3, 733, '2017-12-12', 2, 2, None, 'Navigation'),
    ('BeiDou-3-M10', 43622, 1, 1014, '2018-09-19', 2, 2, None, 'Navigation'),
    ('BeiDou-3-M15', 44337, 1, 1014, '2019-05-17', 2, 2, None, 'Navigation'),
    ('QZSS-1', 37158, 5, 4000, '2010-09-11', 2, 3, None, 'Regional Navigation'),
    
    # Scientific Satellites
    ('Chandra', 25867, 2, 4790, '1999-07-23', 2, 4, None, 'X-ray Observatory'),
    ('Spitzer', 27871, 2, 950, '2003-08-25', 3, 4, None, 'Infrared Telescope'),
    ('Kepler', 34380, 2, 1039, '2009-03-07', 3, 4, None, 'Exoplanet Hunter'),
    ('NuSTAR', 38358, 2, 350, '2012-06-13', 2, 1, None, 'X-ray Telescope'),
    ('SWIFT', 28485, 2, 1470, '2004-11-20', 2, 1, None, 'Gamma-ray Burst'),
    ('Fermi', 33053, 2, 4303, '2008-06-11', 2, 1, None, 'Gamma-ray Observatory'),
    ('XMM-Newton', 25989, 3, 3800, '1999-12-10', 2, 4, None, 'X-ray Observatory'),
    ('Gaia', 39479, 3, 2029, '2013-12-19', 2, 4, None, 'Stellar Mapping'),
    ('SOHO', 23726, 3, 1850, '1995-12-02', 2, 4, None, 'Solar Observatory'),
    ('Hinode', 29479, 5, 875, '2006-09-23', 2, 1, None, 'Solar Observation'),
    
    # Telecommunications
    ('Iridium-NEXT-1', 41917, 2, 860, '2017-01-14', 2, 1, None, 'Mobile Communications'),
    ('Iridium-NEXT-2', 41918, 2, 860, '2017-01-14', 2, 1, None, 'Mobile Communications'),
    ('Iridium-NEXT-10', 42803, 2, 860, '2017-06-25', 2, 1, None, 'Mobile Communications'),
    ('Globalstar-M078', 40945, 2, 700, '2013-02-06', 2, 1, None, 'Mobile Comms'),
    ('O3b-FM17', 42817, 3, 700, '2018-03-09', 2, 2, None, 'Internet Services'),
    ('O3b-FM18', 42818, 3, 700, '2018-03-09', 2, 2, None, 'Internet Services'),
    
    # Technology Demonstration
    ('TechDemoSat-1', 40076, 3, 158, '2014-07-08', 2, 1, None, 'Tech Demo'),
    ('RemoveDebris', 43510, 3, 100, '2018-04-02', 2, 1, None, 'Debris Removal Demo'),
    ('LightSail-2', 44420, 2, 5, '2019-06-25', 2, 1, None, 'Solar Sail Test'),
    ('PRISMA', 35685, 3, 145, '2010-06-15', 3, 1, None, 'Formation Flying'),
    
    # Military/Defense  
    ('USA-290', 45257, 2, 5000, '2019-12-07', 2, 3, None, 'Military Communications'),
    ('USA-298', 45919, 2, 2200, '2020-07-15', 2, 1, None, 'Reconnaissance'),
    ('USA-312', 48939, 2, 3000, '2021-09-27', 2, 1, None, 'Intelligence'),
    ('Kondor-E1', 46265, 4, 1000, '2020-05-27', 2, 1, None, 'Radar Reconnaissance'),
    
    # Small Satellites
    ('PlanetScope-1', 44878, 2, 5, '2020-01-17', 2, 1, None, 'Earth Imaging'),
    ('PlanetScope-2', 44879, 2, 5, '2020-01-17', 2, 1, None, 'Earth Imaging'),
    ('Flock-4P-1', 44881, 2, 5, '2020-01-17', 2, 1, None, 'Imaging Constellation'),
    ('Flock-4P-2', 44882, 2, 5, '2020-01-17', 2, 1, None, 'Imaging Constellation'),
    ('Lemur-2-1', 43114, 2, 5, '2017-12-23', 2, 1, None, 'IoT Communications'),
    ('Lemur-2-2', 43115, 2, 5, '2017-12-23', 2, 1, None, 'IoT Communications'),
    ('Spire-91', 44426, 2, 5, '2019-07-05', 2, 1, None, 'Weather Data'),
    ('Spire-92', 44427, 2, 5, '2019-07-05', 2, 1, None, 'Weather Data'),
    
    # Recent Satellites
    ('Starlink-1007', 44713, 2, 260, '2019-11-11', 2, 1, None, 'Broadband Internet'),
    ('Starlink-1008', 44714, 2, 260, '2019-11-11', 2, 1, None, 'Broadband Internet'),
    ('Starlink-1019', 44715, 2, 260, '2019-11-11', 2, 1, None, 'Broadband Internet'),
    ('OneWeb-0001', 44053, 3, 147, '2019-02-27', 2, 1, None, 'Global Internet'),
    ('OneWeb-0002', 44054, 3, 147, '2019-02-27', 2, 1, None, 'Global Internet'),
    ('Amazonia-1', 47699, 1, 640, '2021-02-28', 2, 5, None, 'Amazon Monitoring'),
    ('EOS-03', 49032, 1, 2268, '2021-08-12', 1, 3, None, 'Earth Observation'),
]

# Filter out duplicates
unique_satellites = []
for sat in satellites:
    if sat[1] not in existing_norads:
        unique_satellites.append(sat)
    else:
        print(f"Skipping {sat[0]} - NORAD {sat[1]} already exists")

print(f"\nInserting {len(unique_satellites)} new satellites...")

# Insert satellites
for sat in unique_satellites:
    try:
        cursor.execute("""
            INSERT INTO Satellite (name, norad_id, manufacturer_id, mass_kg, launch_date, 
                                 status_id, orbit_id, mission_id, purpose, created_by)
            VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s, 1)
        """, sat)
    except Exception as e:
        print(f"Error inserting {sat[0]}: {e}")

conn.commit()

# Verify the count
cursor.execute("SELECT COUNT(*) FROM satellite")
count = cursor.fetchone()[0]
print(f"\nTotal satellites in database: {count}")

cursor.close()
conn.close()

print("Import completed successfully!")
