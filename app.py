# app.py
# Streamlit frontend for Satellite DBMS Project
# Developed for MySQL 8.0 + Streamlit 1.30+
# Demonstrates views, procedures, functions, triggers, and analytics.

import streamlit as st
import pandas as pd
import mysql.connector
from mysql.connector import Error
from datetime import datetime

# ---------------------------------------------------------
# DATABASE CONNECTION
# ---------------------------------------------------------

def get_connection():
    return mysql.connector.connect(
        host="localhost",
        user="root",         # change to your MySQL username
        password="root123",  # change to your MySQL password (empty string if no password)
        database="satdb",
        ssl_disabled=True
    )

def run_query(query, params=None):
    conn = get_connection()
    try:
        df = pd.read_sql(query, conn, params=params)
        return df
    except Exception as e:
        st.error(f"Query failed: {e}")
    finally:
        conn.close()

def call_procedure(proc_name, args, fetch_results=False):
    conn = get_connection()
    cur = conn.cursor()
    try:
        cur.callproc(proc_name, args)
        
        # If the procedure returns a result set, fetch it
        if fetch_results:
            # Fetch results from the stored procedure
            result = None
            for result_set in cur.stored_results():
                columns = [desc[0] for desc in result_set.description]
                rows = result_set.fetchall()
                if rows:
                    result = pd.DataFrame(rows, columns=columns)
            conn.commit()
            return result
        else:
            conn.commit()
            st.success(f"✅ Operation completed successfully!")
            return None
    except Exception as e:
        # Extract the meaningful error message from SQL
        error_message = str(e)
        if "SQLSTATE" in error_message or "MySQL" in error_message:
            # Clean up the error message to show only the user-friendly part
            if ":" in error_message:
                error_message = error_message.split(":")[-1].strip()
        st.error(f"❌ {error_message}")
        return None
    finally:
        cur.close()
        conn.close()

# ---------------------------------------------------------
# STREAMLIT PAGE CONFIG
# ---------------------------------------------------------
st.set_page_config(page_title="Satellite DBMS", layout="wide")
st.title("🛰️ Satellite Database Management System")

menu = [
    "Dashboard",
    "Search Satellites",
    "Add Satellite",
    "Update Satellite",
    "Manage Lookup Data",
    "Record Maintenance",
    "Transfer Ownership",
    "Communication Links",
    "Administrative Tools",
    "Run SQL Query",
    "Audit & Triggers Log",
    "Analytics"
]
choice = st.sidebar.selectbox("Navigation", menu)

# ---------------------------------------------------------
# DASHBOARD (uses views)
# ---------------------------------------------------------
if choice == "Dashboard":
    st.header("🌍 Satellite Dashboard")
    
    # Satellite Summary using stored procedure
    st.subheader("📊 Comprehensive Satellite Summary")
    st.caption("Using stored procedure: sp_satellite_summary()")
    try:
        summary_df = call_procedure("sp_satellite_summary", [], fetch_results=True)
        if summary_df is not None and not summary_df.empty:
            # Show key metrics at the top
            col1, col2, col3, col4 = st.columns(4)
            with col1:
                st.metric("Total Satellites", len(summary_df))
            with col2:
                avg_age = summary_df['age_years'].mean() if 'age_years' in summary_df.columns else 0
                st.metric("Avg Age (years)", f"{avg_age:.1f}")
            with col3:
                total_maint = summary_df['maint_events'].sum() if 'maint_events' in summary_df.columns else 0
                st.metric("Total Maintenance", int(total_maint))
            with col4:
                active_count = len(summary_df[summary_df['status'] == 'active']) if 'status' in summary_df.columns else 0
                st.metric("Active Satellites", active_count)
            
            st.dataframe(summary_df, use_container_width=True)
        else:
            st.info("No satellite data available")
    except Exception as e:
        st.error(f"Error calling sp_satellite_summary: {str(e)}")
    
    st.divider()
    col1, col2 = st.columns(2)

    with col1:
        st.subheader("📡 Agency Overview")
        st.caption("View: vw_agency_satellite_summary")
        df2 = run_query("SELECT * FROM vw_agency_satellite_summary;")
        if df2 is not None and not df2.empty:
            st.bar_chart(df2.set_index("agency_name")["total_satellites"])
            st.dataframe(df2, use_container_width=True)
        else:
            st.info("No agency data available")

    with col2:
        st.subheader("🌐 Ground Station Coverage")
        st.caption("View: vw_groundstation_coverage")
        df_gs = run_query("SELECT * FROM vw_groundstation_coverage;")
        if df_gs is not None and not df_gs.empty:
            st.dataframe(df_gs, use_container_width=True)
        else:
            st.info("No ground station data available")

    st.divider()
    st.subheader("🚀 Satellite-Mission Relationships")
    st.caption("View: vw_satellite_mission_pair")
    df3 = run_query("SELECT * FROM vw_satellite_mission_pair LIMIT 30;")
    if df3 is not None and not df3.empty:
        st.dataframe(df3, use_container_width=True)
    else:
        st.info("No satellite-mission data available")

# ---------------------------------------------------------
# SEARCH SATELLITES
# ---------------------------------------------------------
elif choice == "Search Satellites":
    st.header("🔍 Search Satellites")
    
    # Search options
    search_type = st.radio("Search by:", ["Satellite Name", "NORAD ID", "Status", "Orbit Type", "All Satellites"])
    
    if search_type == "Satellite Name":
        search_term = st.text_input("Enter satellite name (partial match allowed)")
        if st.button("Search") and search_term:
            query = """
                SELECT s.sat_id, s.name, s.norad_id, s.mass_kg, s.launch_date,
                       st.name as status, o.name as orbit, s.purpose
                FROM satellite s
                LEFT JOIN status st ON s.status_id = st.status_id
                LEFT JOIN orbit o ON s.orbit_id = o.orbit_id
                WHERE s.name LIKE %s
                ORDER BY s.name
            """
            df = run_query(query, params=(f"%{search_term}%",))
            if df is not None and not df.empty:
                st.success(f"Found {len(df)} satellite(s)")
                st.dataframe(df, use_container_width=True)
            else:
                st.warning("No satellites found matching your search.")
    
    elif search_type == "NORAD ID":
        norad_id = st.number_input("Enter NORAD ID", min_value=1, value=1)
        if st.button("Search"):
            query = """
                SELECT s.sat_id, s.name, s.norad_id, s.mass_kg, s.launch_date,
                       st.name as status, o.name as orbit, s.purpose,
                       m.name as manufacturer
                FROM satellite s
                LEFT JOIN status st ON s.status_id = st.status_id
                LEFT JOIN orbit o ON s.orbit_id = o.orbit_id
                LEFT JOIN manufacturer m ON s.manufacturer_id = m.manufacturer_id
                WHERE s.norad_id = %s
            """
            df = run_query(query, params=(norad_id,))
            if df is not None and not df.empty:
                st.success("Satellite found!")
                st.dataframe(df, use_container_width=True)
                
                # Show additional details
                sat_id = df.iloc[0]['sat_id']
                
                # Show agencies associated with this satellite
                st.subheader("Associated Agencies")
                agency_query = """
                    SELECT a.name as agency_name, sa.role
                    FROM satelliteagency sa
                    JOIN agency a ON sa.agency_id = a.agency_id
                    WHERE sa.sat_id = %s
                """
                agency_df = run_query(agency_query, params=(sat_id,))
                if agency_df is not None and not agency_df.empty:
                    st.dataframe(agency_df, use_container_width=True)
                
                # Show maintenance history
                st.subheader("Maintenance History")
                maint_query = """
                    SELECT ml.event_date, ml.description, ml.severity, ml.next_due,
                           u.name as performed_by
                    FROM maintenancelog ml
                    LEFT JOIN useraccount u ON ml.performed_by = u.user_id
                    WHERE ml.sat_id = %s
                    ORDER BY ml.event_date DESC
                    LIMIT 10
                """
                maint_df = run_query(maint_query, params=(sat_id,))
                if maint_df is not None and not maint_df.empty:
                    st.dataframe(maint_df, use_container_width=True)
                else:
                    st.info("No maintenance records found.")
            else:
                st.warning("No satellite found with this NORAD ID.")
    
    elif search_type == "Status":
        status_df = run_query("SELECT status_id, name FROM status ORDER BY name")
        if status_df is not None and not status_df.empty:
            status_options = {row['name']: row['status_id'] for _, row in status_df.iterrows()}
            selected_status = st.selectbox("Select Status", options=list(status_options.keys()))
            
            if st.button("Search"):
                query = """
                    SELECT s.sat_id, s.name, s.norad_id, s.mass_kg, s.launch_date,
                           o.name as orbit, s.purpose
                    FROM satellite s
                    LEFT JOIN orbit o ON s.orbit_id = o.orbit_id
                    WHERE s.status_id = %s
                    ORDER BY s.name
                """
                df = run_query(query, params=(status_options[selected_status],))
                if df is not None and not df.empty:
                    st.success(f"Found {len(df)} satellite(s) with status '{selected_status}'")
                    st.dataframe(df, use_container_width=True)
                else:
                    st.warning(f"No satellites found with status '{selected_status}'.")
    
    elif search_type == "Orbit Type":
        orbit_df = run_query("SELECT orbit_id, name, description FROM orbit ORDER BY name")
        if orbit_df is not None and not orbit_df.empty:
            orbit_options = {f"{row['name']} - {row['description']}": row['orbit_id'] 
                           for _, row in orbit_df.iterrows()}
            selected_orbit = st.selectbox("Select Orbit Type", options=list(orbit_options.keys()))
            
            if st.button("Search"):
                query = """
                    SELECT s.sat_id, s.name, s.norad_id, s.mass_kg, s.launch_date,
                           st.name as status, s.purpose
                    FROM satellite s
                    LEFT JOIN status st ON s.status_id = st.status_id
                    WHERE s.orbit_id = %s
                    ORDER BY s.name
                """
                df = run_query(query, params=(orbit_options[selected_orbit],))
                if df is not None and not df.empty:
                    st.success(f"Found {len(df)} satellite(s) in this orbit")
                    st.dataframe(df, use_container_width=True)
                else:
                    st.warning("No satellites found in this orbit type.")
    
    elif search_type == "All Satellites":
        if st.button("Load All Satellites"):
            query = """
                SELECT s.sat_id, s.name, s.norad_id, s.mass_kg, s.launch_date,
                       st.name as status, o.name as orbit, s.purpose
                FROM satellite s
                LEFT JOIN status st ON s.status_id = st.status_id
                LEFT JOIN orbit o ON s.orbit_id = o.orbit_id
                ORDER BY s.name
            """
            df = run_query(query)
            if df is not None and not df.empty:
                st.success(f"Total satellites in database: {len(df)}")
                st.dataframe(df, use_container_width=True)
            else:
                st.warning("No satellites found in the database.")

# ---------------------------------------------------------
# ADD SATELLITE (uses sp_add_satellite)
# ---------------------------------------------------------
elif choice == "Add Satellite":
    st.header("🛰️ Add New Satellite")
    
    # Fetch lookup data for dropdowns
    manufacturers_df = run_query("SELECT manufacturer_id, name FROM manufacturer ORDER BY name")
    statuses_df = run_query("SELECT status_id, name FROM status ORDER BY name")
    orbits_df = run_query("SELECT orbit_id, name, description FROM orbit ORDER BY name")
    missions_df = run_query("SELECT mission_id, name FROM mission ORDER BY name")
    users_df = run_query("SELECT user_id, name FROM useraccount ORDER BY name")

    with st.form("add_satellite"):
        col1, col2 = st.columns(2)
        
        with col1:
            name = st.text_input("Satellite Name *", help="Required field")
            
            norad = st.number_input("NORAD ID *", value=999999, min_value=1, 
                                   help="Unique identifier from NORAD (must be unique)")
            
            # Manufacturer dropdown
            if manufacturers_df is not None and not manufacturers_df.empty:
                manufacturer_options = {f"{row['name']}": row['manufacturer_id'] 
                                      for _, row in manufacturers_df.iterrows()}
                manufacturer_selection = st.selectbox("Manufacturer *", options=list(manufacturer_options.keys()))
                manufacturer_id = manufacturer_options[manufacturer_selection]
            else:
                manufacturer_id = st.number_input("Manufacturer ID", min_value=1)
            
            mass = st.number_input("Mass (kg) *", min_value=0.1, value=500.0, 
                                  help="Satellite mass in kilograms (must be > 0)")
            
            launch_date = st.date_input("Launch Date *", datetime.today())
            
        with col2:
            # Status dropdown
            if statuses_df is not None and not statuses_df.empty:
                status_options = {f"{row['name']}": row['status_id'] 
                                for _, row in statuses_df.iterrows()}
                status_selection = st.selectbox("Status *", options=list(status_options.keys()))
                status_id = status_options[status_selection]
            else:
                status_id = st.number_input("Status ID", min_value=1)
            
            # Orbit dropdown
            if orbits_df is not None and not orbits_df.empty:
                orbit_options = {f"{row['name']} - {row['description']}": row['orbit_id'] 
                               for _, row in orbits_df.iterrows()}
                orbit_selection = st.selectbox("Orbit Type *", options=list(orbit_options.keys()))
                orbit_id = orbit_options[orbit_selection]
            else:
                orbit_id = st.number_input("Orbit ID", min_value=1)
            
            # Mission dropdown (optional)
            if missions_df is not None and not missions_df.empty:
                mission_options = {"None (No Mission)": 0}
                mission_options.update({f"{row['name']}": row['mission_id'] 
                                      for _, row in missions_df.iterrows()})
                mission_selection = st.selectbox("Mission (Optional)", options=list(mission_options.keys()))
                mission_id = mission_options[mission_selection]
            else:
                mission_id = st.number_input("Mission ID (optional, 0 if none)", min_value=0)
        
        purpose = st.text_input("Purpose *", help="Primary purpose or mission of the satellite")
        
        # User dropdown
        if users_df is not None and not users_df.empty:
            user_options = {f"{row['name']}": row['user_id'] 
                          for _, row in users_df.iterrows()}
            user_selection = st.selectbox("Created By *", options=list(user_options.keys()))
            created_by = user_options[user_selection]
        else:
            created_by = st.number_input("Created By (User ID)", min_value=1, value=1)
        
        st.caption("* Required fields")
        st.info("💡 Validation is enforced by database triggers")
        submit = st.form_submit_button("Add Satellite")

        if submit:
            mission_val = mission_id if mission_id != 0 else None
            # Let SQL triggers handle all validation
            call_procedure(
                "sp_add_satellite",
                [name, norad, manufacturer_id, mass, launch_date,
                 status_id, orbit_id, mission_val, purpose, created_by]
                )

# ---------------------------------------------------------
# UPDATE SATELLITE
# ---------------------------------------------------------
elif choice == "Update Satellite":
    st.header("✏️ Update Satellite")
    
    tab1, tab2 = st.tabs(["Assign Mission to Satellite", "Add Satellites to Mission"])
    
    # TAB 1: Assign Mission to Satellite
    with tab1:
        st.subheader("Assign Mission to Satellite")
        st.write("Select a satellite and assign it to a mission.")
        
        # Fetch satellites
        satellites_df = run_query("SELECT sat_id, name, mission_id FROM satellite ORDER BY name")
        
        if satellites_df is not None and not satellites_df.empty:
            # Show satellites without missions
            no_mission_df = satellites_df[satellites_df['mission_id'].isna()]
            if not no_mission_df.empty:
                st.info(f"ℹ️ {len(no_mission_df)} satellite(s) currently have no mission assigned")
            
            satellite_options = {f"{row['sat_id']} - {row['name']}": row['sat_id'] 
                               for _, row in satellites_df.iterrows()}
            
            with st.form("update_satellite_single"):
                sat_selection = st.selectbox("Select Satellite *", options=list(satellite_options.keys()),
                                            help="Choose the satellite to update")
                sat_id = satellite_options[sat_selection]
                
                # Get current satellite info
                sat_info = run_query("""
                    SELECT s.name, s.mission_id, m.name as mission_name
                    FROM satellite s
                    LEFT JOIN mission m ON s.mission_id = m.mission_id
                    WHERE s.sat_id = %s
                """, params=(sat_id,))
                
                if sat_info is not None and not sat_info.empty:
                    current_mission = sat_info.iloc[0]['mission_name']
                    if current_mission:
                        st.info(f"📌 Current Mission: {current_mission}")
                    else:
                        st.warning("⚠️ No mission currently assigned")
                
                # Mission dropdown
                missions_df = run_query("SELECT mission_id, name, launch_date FROM mission ORDER BY name")
                if missions_df is not None and not missions_df.empty:
                    mission_options = {"Remove Mission Assignment": None}
                    mission_options.update({f"{row['name']} ({row['launch_date']})": row['mission_id'] 
                                          for _, row in missions_df.iterrows()})
                    mission_selection = st.selectbox("Mission", options=list(mission_options.keys()),
                                                    help="Select a mission or remove current assignment")
                    new_mission_id = mission_options[mission_selection]
                else:
                    st.warning("No missions available. Please add missions first.")
                    new_mission_id = None
                
                submit = st.form_submit_button("Update Satellite")
                
                if submit:
                    try:
                        conn = get_connection()
                        cursor = conn.cursor()
                        cursor.execute("""
                            UPDATE Satellite 
                            SET mission_id = %s
                            WHERE sat_id = %s
                        """, (new_mission_id, sat_id))
                        conn.commit()
                        cursor.close()
                        conn.close()
                        
                        if new_mission_id:
                            st.success("✅ Mission assigned successfully!")
                        else:
                            st.success("✅ Mission assignment removed successfully!")
                        st.rerun()
                    except Exception as e:
                        error_message = str(e)
                        if ":" in error_message:
                            error_message = error_message.split(":")[-1].strip()
                        st.error(f"❌ {error_message}")
        else:
            st.warning("No satellites found in the database.")
    
    # TAB 2: Add Satellites to Mission
    with tab2:
        st.subheader("Add Satellites to Mission")
        st.write("Select a mission and assign multiple satellites to it.")
        
        # Fetch missions
        missions_df = run_query("SELECT mission_id, name, launch_date, launch_site FROM mission ORDER BY name")
        
        if missions_df is not None and not missions_df.empty:
            mission_options = {f"{row['name']} ({row['launch_date']})": row['mission_id'] 
                             for _, row in missions_df.iterrows()}
            
            mission_selection = st.selectbox("Select Mission *", options=list(mission_options.keys()),
                                           help="Choose the mission to add satellites to", key="mission_select_tab2")
            selected_mission_id = mission_options[mission_selection]
            
            # Show current satellites in this mission
            current_sats = run_query("""
                SELECT sat_id, name 
                FROM satellite 
                WHERE mission_id = %s
                ORDER BY name
            """, params=(selected_mission_id,))
            
            if current_sats is not None and not current_sats.empty:
                st.success(f"✅ {len(current_sats)} satellite(s) currently in this mission:")
                st.dataframe(current_sats, use_container_width=True)
            else:
                st.info("ℹ️ No satellites currently assigned to this mission")
            
            # Fetch available satellites (those without missions or with different missions)
            available_sats = run_query("""
                SELECT sat_id, name, 
                       CASE 
                           WHEN mission_id IS NULL THEN 'No Mission'
                           ELSE CONCAT('Mission ID: ', mission_id)
                       END as current_status
                FROM satellite 
                WHERE mission_id IS NULL OR mission_id != %s
                ORDER BY mission_id IS NULL DESC, name
            """, params=(selected_mission_id,))
            
            if available_sats is not None and not available_sats.empty:
                with st.form("add_satellites_to_mission"):
                    st.write("**Available Satellites:**")
                    
                    # Create multiselect with satellite names
                    sat_options = {f"{row['name']} ({row['current_status']})": row['sat_id'] 
                                 for _, row in available_sats.iterrows()}
                    
                    selected_sats = st.multiselect(
                        "Select Satellites to Add *",
                        options=list(sat_options.keys()),
                        help="Select one or more satellites to assign to this mission"
                    )
                    
                    submit = st.form_submit_button("Add Satellites to Mission")
                    
                    if submit:
                        if not selected_sats:
                            st.warning("⚠️ Please select at least one satellite")
                        else:
                            try:
                                conn = get_connection()
                                cursor = conn.cursor()
                                
                                # Update all selected satellites
                                sat_ids = [sat_options[sat] for sat in selected_sats]
                                for sat_id in sat_ids:
                                    cursor.execute("""
                                        UPDATE Satellite 
                                        SET mission_id = %s
                                        WHERE sat_id = %s
                                    """, (selected_mission_id, sat_id))
                                
                                conn.commit()
                                cursor.close()
                                conn.close()
                                
                                st.success(f"✅ {len(sat_ids)} satellite(s) added to mission successfully!")
                                st.rerun()
                            except Exception as e:
                                error_message = str(e)
                                if ":" in error_message:
                                    error_message = error_message.split(":")[-1].strip()
                                st.error(f"❌ {error_message}")
            else:
                st.info("ℹ️ All satellites are already assigned to this mission")
        else:
            st.warning("No missions found. Please add missions first.")

# ---------------------------------------------------------
# MANAGE LOOKUP DATA
# ---------------------------------------------------------
elif choice == "Manage Lookup Data":
    st.header("📋 Manage Lookup Data")
    st.write("Add new manufacturers, agencies, missions, users, and other lookup data.")
    
    tab1, tab2, tab3, tab4, tab5 = st.tabs(["Missions", "Manufacturers", "Agencies", "Users", "Launch Vehicles"])
    
    # TAB 1: MISSIONS
    with tab1:
        st.subheader("➕ Add New Mission")
        
        # Show existing missions
        missions_df = run_query("SELECT mission_id, name, launch_date, launch_site FROM mission ORDER BY launch_date DESC")
        if missions_df is not None and not missions_df.empty:
            st.dataframe(missions_df, use_container_width=True)
        
        with st.form("add_mission"):
            col1, col2 = st.columns(2)
            with col1:
                mission_name = st.text_input("Mission Name *")
                launch_date = st.date_input("Launch Date *", datetime.today())
            with col2:
                launch_site = st.text_input("Launch Site *", placeholder="e.g., Cape Canaveral")
                description = st.text_area("Description", placeholder="Mission objectives and details")
            
            # Launch Vehicle dropdown (optional)
            lv_df = run_query("SELECT lv_id, name FROM launchvehicle ORDER BY name")
            if lv_df is not None and not lv_df.empty:
                lv_options = {"None": None}
                lv_options.update({f"{row['name']}": row['lv_id'] for _, row in lv_df.iterrows()})
                lv_selection = st.selectbox("Launch Vehicle (Optional)", options=list(lv_options.keys()))
                lv_id = lv_options[lv_selection]
            else:
                lv_id = None
            
            submit = st.form_submit_button("Add Mission")
            if submit:
                try:
                    conn = get_connection()
                    cursor = conn.cursor()
                    cursor.execute("""
                        INSERT INTO Mission (name, launch_date, lv_id, launch_site, description)
                        VALUES (%s, %s, %s, %s, %s)
                    """, (mission_name, launch_date, lv_id, launch_site, description))
                    conn.commit()
                    cursor.close()
                    conn.close()
                    st.success("✅ Mission added successfully!")
                    st.rerun()
                except Exception as e:
                    st.error(f"❌ {str(e)}")
    
    # TAB 2: MANUFACTURERS
    with tab2:
        st.subheader("➕ Add New Manufacturer")
        
        # Show existing manufacturers
        mfg_df = run_query("SELECT manufacturer_id, name, country, website FROM manufacturer ORDER BY name")
        if mfg_df is not None and not mfg_df.empty:
            st.dataframe(mfg_df, use_container_width=True)
        
        with st.form("add_manufacturer"):
            col1, col2 = st.columns(2)
            with col1:
                mfg_name = st.text_input("Manufacturer Name *")
                country = st.text_input("Country *")
            with col2:
                website = st.text_input("Website", placeholder="https://example.com")
            
            submit = st.form_submit_button("Add Manufacturer")
            if submit:
                try:
                    conn = get_connection()
                    cursor = conn.cursor()
                    cursor.execute("""
                        INSERT INTO Manufacturer (name, country, website)
                        VALUES (%s, %s, %s)
                    """, (mfg_name, country, website if website else None))
                    conn.commit()
                    cursor.close()
                    conn.close()
                    st.success("✅ Manufacturer added successfully!")
                    st.rerun()
                except Exception as e:
                    st.error(f"❌ {str(e)}")
    
    # TAB 3: AGENCIES
    with tab3:
        st.subheader("➕ Add New Agency")
        
        # Show existing agencies
        agency_df = run_query("SELECT agency_id, name, country, contact_email FROM agency ORDER BY name")
        if agency_df is not None and not agency_df.empty:
            st.dataframe(agency_df, use_container_width=True)
        
        with st.form("add_agency"):
            col1, col2 = st.columns(2)
            with col1:
                agency_name = st.text_input("Agency Name *")
                country = st.text_input("Country *")
            with col2:
                contact_email = st.text_input("Contact Email", placeholder="contact@agency.com")
            
            submit = st.form_submit_button("Add Agency")
            if submit:
                try:
                    conn = get_connection()
                    cursor = conn.cursor()
                    cursor.execute("""
                        INSERT INTO Agency (name, country, contact_email)
                        VALUES (%s, %s, %s)
                    """, (agency_name, country, contact_email if contact_email else None))
                    conn.commit()
                    cursor.close()
                    conn.close()
                    st.success("✅ Agency added successfully!")
                    st.rerun()
                except Exception as e:
                    st.error(f"❌ {str(e)}")
    
    # TAB 4: USERS
    with tab4:
        st.subheader("➕ Add New User")
        
        # Show existing users
        users_df = run_query("SELECT user_id, name, email, role FROM useraccount ORDER BY name")
        if users_df is not None and not users_df.empty:
            st.dataframe(users_df, use_container_width=True)
        
        with st.form("add_user"):
            col1, col2 = st.columns(2)
            with col1:
                user_name = st.text_input("User Name *")
                email = st.text_input("Email *", placeholder="user@example.com")
            with col2:
                role = st.selectbox("Role *", ["engineer", "mission_manager", "analyst", "technician", "admin"])
            
            submit = st.form_submit_button("Add User")
            if submit:
                try:
                    conn = get_connection()
                    cursor = conn.cursor()
                    cursor.execute("""
                        INSERT INTO UserAccount (name, email, role)
                        VALUES (%s, %s, %s)
                    """, (user_name, email, role))
                    conn.commit()
                    cursor.close()
                    conn.close()
                    st.success("✅ User added successfully!")
                    st.rerun()
                except Exception as e:
                    st.error(f"❌ {str(e)}")
    
    # TAB 5: LAUNCH VEHICLES
    with tab5:
        st.subheader("➕ Add New Launch Vehicle")
        
        # Show existing launch vehicles
        lv_df = run_query("SELECT lv_id, name, family, capacity_kg, manufacturer_id FROM launchvehicle ORDER BY name")
        if lv_df is not None and not lv_df.empty:
            st.dataframe(lv_df, use_container_width=True)
        
        with st.form("add_launch_vehicle"):
            col1, col2 = st.columns(2)
            with col1:
                lv_name = st.text_input("Launch Vehicle Name *")
                family = st.text_input("Family", placeholder="e.g., Falcon, Ariane")
            with col2:
                capacity_kg = st.number_input("Capacity (kg)", min_value=0, value=10000)
                
                # Manufacturer dropdown
                mfg_df = run_query("SELECT manufacturer_id, name FROM manufacturer ORDER BY name")
                if mfg_df is not None and not mfg_df.empty:
                    mfg_options = {"None": None}
                    mfg_options.update({f"{row['name']}": row['manufacturer_id'] for _, row in mfg_df.iterrows()})
                    mfg_selection = st.selectbox("Manufacturer", options=list(mfg_options.keys()))
                    manufacturer_id = mfg_options[mfg_selection]
                else:
                    manufacturer_id = None
            
            submit = st.form_submit_button("Add Launch Vehicle")
            if submit:
                try:
                    conn = get_connection()
                    cursor = conn.cursor()
                    cursor.execute("""
                        INSERT INTO LaunchVehicle (name, manufacturer_id, family, capacity_kg)
                        VALUES (%s, %s, %s, %s)
                    """, (lv_name, manufacturer_id, family if family else None, capacity_kg))
                    conn.commit()
                    cursor.close()
                    conn.close()
                    st.success("✅ Launch Vehicle added successfully!")
                    st.rerun()
                except Exception as e:
                    st.error(f"❌ {str(e)}")

# ---------------------------------------------------------
# RECORD MAINTENANCE (uses sp_record_maintenance)
# ---------------------------------------------------------
elif choice == "Record Maintenance":
    st.header("🔧 Record Maintenance")

    # Fetch available satellites and users
    satellites_df = run_query("SELECT sat_id, name FROM satellite ORDER BY sat_id")
    users_df = run_query("SELECT user_id, name FROM useraccount ORDER BY name")
    
    if satellites_df is not None and not satellites_df.empty:
        satellite_options = {f"{row['sat_id']} - {row['name']}": row['sat_id'] 
                           for _, row in satellites_df.iterrows()}
        
        with st.form("maintenance_form"):
            sat_selection = st.selectbox("Select Satellite *", options=list(satellite_options.keys()),
                                        help="Choose the satellite for maintenance")
            sat_id = satellite_options[sat_selection]
            
            # User dropdown
            if users_df is not None and not users_df.empty:
                user_options = {f"{row['name']}": row['user_id'] 
                              for _, row in users_df.iterrows()}
                user_selection = st.selectbox("Performed By *", options=list(user_options.keys()))
                user_id = user_options[user_selection]
            else:
                user_id = st.number_input("Performed By (User ID)", min_value=1)
            
            event_date = st.date_input("Event Date *", datetime.today())
            desc = st.text_area("Maintenance Description *", 
                              help="Describe the maintenance work performed")
            next_due = st.date_input("Next Due Date *", datetime.today())
            severity = st.selectbox("Severity *", ["low", "medium", "high"],
                                  help="High severity will automatically set satellite status to 'under-maintenance'")
            
            st.caption("* Required fields")
            st.info("💡 Validation is enforced by database triggers")
            submit = st.form_submit_button("Submit Maintenance")

            if submit:
                # Let SQL triggers handle validation
                call_procedure(
                    "sp_record_maintenance",
                    [sat_id, user_id, event_date, desc, next_due, severity]
                )
    else:
        st.warning("No satellites found in the database. Please add satellites first.")

# ---------------------------------------------------------
# TRANSFER OWNERSHIP (uses sp_transfer_ownership)
# ---------------------------------------------------------
elif choice == "Transfer Ownership":
    st.header("🏢 Transfer Satellite Ownership")

    # Fetch available satellites
    satellites_df = run_query("SELECT sat_id, name FROM satellite ORDER BY sat_id")
    # Fetch available agencies
    agencies_df = run_query("SELECT agency_id, name, country FROM agency ORDER BY name")
    
    if satellites_df is not None and not satellites_df.empty and agencies_df is not None and not agencies_df.empty:
        satellite_options = {f"{row['sat_id']} - {row['name']}": row['sat_id'] 
                           for _, row in satellites_df.iterrows()}
        agency_options = {f"{row['name']} ({row['country']})": row['agency_id'] 
                         for _, row in agencies_df.iterrows()}
        
        with st.form("transfer_form"):
            sat_selection = st.selectbox("Select Satellite *", options=list(satellite_options.keys()),
                                        help="Choose the satellite to transfer")
            sat_id = satellite_options[sat_selection]
            
            # Show current ownership
            current_ownership = run_query("""
                SELECT a.name as agency_name, sa.role 
                FROM satelliteagency sa 
                JOIN agency a ON sa.agency_id = a.agency_id 
                WHERE sa.sat_id = %s AND sa.role = 'owner'
            """, params=(sat_id,))
            
            if current_ownership is not None and not current_ownership.empty:
                st.info(f"ℹ️ Current Owner: {current_ownership.iloc[0]['agency_name']}")
            
            old_agency_selection = st.selectbox("Old Agency (Current Owner) *", 
                                               options=list(agency_options.keys()),
                                               help="Select the agency currently owning the satellite")
            old_agency = agency_options[old_agency_selection]
            
            new_agency_selection = st.selectbox("New Agency (New Owner) *", 
                                               options=list(agency_options.keys()),
                                               help="Select the agency that will take ownership")
            new_agency = agency_options[new_agency_selection]
            
            st.caption("* Required fields")
            st.info("💡 Validation is enforced by stored procedure")
            submit = st.form_submit_button("Transfer Ownership")

            if submit:
                # Let stored procedure handle validation
                call_procedure("sp_transfer_ownership", [sat_id, old_agency, new_agency])
    else:
        st.warning("No satellites or agencies found in the database. Please add them first.")

# ---------------------------------------------------------
# RUN SQL QUERY (read-only for safety)
# ---------------------------------------------------------
# ---------------------------------------------------------
# COMMUNICATION LINKS
# ---------------------------------------------------------
elif choice == "Communication Links":
    st.header("📡 Communication Links Management")
    st.write("Manage communication links between satellites and ground stations.")
    
    tab1, tab2, tab3 = st.tabs(["View Links", "Add Link", "Ground Stations"])
    
    # TAB 1: View Links
    with tab1:
        st.subheader("Current Communication Links")
        links_df = run_query("""
            SELECT cl.link_id, s.name AS Satellite, gs.name AS GroundStation,
                   cl.downlink_band AS DownlinkBand, cl.uplink_band AS UplinkBand,
                   cl.first_contact AS FirstContact, cl.last_contact AS LastContact,
                   cl.contact_count AS ContactCount
            FROM CommLink cl
            JOIN Satellite s ON cl.sat_id = s.sat_id
            JOIN GroundStation gs ON cl.gs_id = gs.gs_id
            ORDER BY cl.last_contact DESC
        """)
        if links_df is not None and not links_df.empty:
            st.dataframe(links_df, use_container_width=True)
        else:
            st.info("No communication links found")
    
    # TAB 2: Add Link
    with tab2:
        st.subheader("Add New Communication Link")
        
        # Fetch satellites
        sats_df = run_query("SELECT sat_id, name FROM Satellite ORDER BY name")
        # Fetch ground stations
        gs_df = run_query("SELECT gs_id, name, latitude, longitude FROM GroundStation ORDER BY name")
        
        if sats_df is not None and not sats_df.empty and gs_df is not None and not gs_df.empty:
            with st.form("add_comm_link"):
                col1, col2 = st.columns(2)
                
                with col1:
                    sat_options = {f"{row['name']}": row['sat_id'] for _, row in sats_df.iterrows()}
                    sat_sel = st.selectbox("Satellite *", options=list(sat_options.keys()))
                    sat_id = sat_options[sat_sel]
                    
                    downlink = st.selectbox("Downlink Band *", options=['S', 'X', 'Ka', 'Ku', 'C', 'L'])
                    uplink = st.selectbox("Uplink Band *", options=['S', 'X', 'Ka', 'Ku', 'C', 'L'])
                
                with col2:
                    gs_options = {f"{row['name']} ({row['latitude']}, {row['longitude']})": row['gs_id'] 
                                 for _, row in gs_df.iterrows()}
                    gs_sel = st.selectbox("Ground Station *", options=list(gs_options.keys()))
                    gs_id = gs_options[gs_sel]
                    
                    first_contact = st.date_input("First Contact Date", value=None)
                    last_contact = st.date_input("Last Contact Date", value=None)
                
                submit = st.form_submit_button("Add Communication Link")
                
                if submit:
                    try:
                        conn = get_connection()
                        cursor = conn.cursor()
                        cursor.execute("""
                            INSERT INTO CommLink (sat_id, gs_id, downlink_band, uplink_band, first_contact, last_contact, contact_count)
                            VALUES (%s, %s, %s, %s, %s, %s, %s)
                        """, (sat_id, gs_id, downlink, uplink, first_contact, last_contact, 1))
                        conn.commit()
                        cursor.close()
                        conn.close()
                        st.success("✅ Communication link added successfully!")
                        st.rerun()
                    except Exception as e:
                        error_message = str(e)
                        if ":" in error_message:
                            error_message = error_message.split(":")[-1].strip()
                        st.error(f"❌ {error_message}")
        else:
            st.warning("Please ensure satellites and ground stations exist before adding links.")
    
    # TAB 3: Ground Stations
    with tab3:
        st.subheader("Ground Stations")
        gs_df = run_query("""
            SELECT gs.gs_id, gs.name, gs.latitude, gs.longitude,
                   COUNT(cl.link_id) AS TotalLinks
            FROM GroundStation gs
            LEFT JOIN CommLink cl ON gs.gs_id = cl.gs_id
            GROUP BY gs.gs_id, gs.name, gs.latitude, gs.longitude
            ORDER BY TotalLinks DESC
        """)
        if gs_df is not None and not gs_df.empty:
            st.dataframe(gs_df, use_container_width=True)
        else:
            st.info("No ground stations found")
        
        st.divider()
        st.subheader("Add New Ground Station")
        with st.form("add_ground_station"):
            col1, col2 = st.columns(2)
            with col1:
                gs_name = st.text_input("Ground Station Name *")
                latitude = st.number_input("Latitude *", min_value=-90.0, max_value=90.0, value=0.0, step=0.1)
            with col2:
                longitude = st.number_input("Longitude *", min_value=-180.0, max_value=180.0, value=0.0, step=0.1)
            
            submit_gs = st.form_submit_button("Add Ground Station")
            if submit_gs:
                if not gs_name.strip():
                    st.error("❌ Ground station name is required")
                else:
                    try:
                        conn = get_connection()
                        cursor = conn.cursor()
                        cursor.execute("""
                            INSERT INTO GroundStation (name, latitude, longitude)
                            VALUES (%s, %s, %s)
                        """, (gs_name, latitude, longitude))
                        conn.commit()
                        cursor.close()
                        conn.close()
                        st.success("✅ Ground station added successfully!")
                        st.rerun()
                    except Exception as e:
                        error_message = str(e)
                        if ":" in error_message:
                            error_message = error_message.split(":")[-1].strip()
                        st.error(f"❌ {error_message}")

# ---------------------------------------------------------
# ADMINISTRATIVE TOOLS
# ---------------------------------------------------------
elif choice == "Administrative Tools":
    st.header("🔧 Administrative Tools")
    st.write("Advanced database management and cleanup operations.")
    
    tab1, tab2 = st.tabs(["Purge Inactive Satellites", "Database Functions"])
    
    # TAB 1: Purge Inactive
    with tab1:
        st.subheader("🗑️ Purge Old Inactive Satellites")
        st.warning("⚠️ This action will permanently delete satellites marked as 'inactive' launched before the specified year.")
        
        # Count inactive satellites
        inactive_df = run_query("""
            SELECT YEAR(launch_date) AS LaunchYear, COUNT(*) AS Count
            FROM Satellite s
            JOIN Status st ON s.status_id = st.status_id
            WHERE st.name = 'inactive'
            GROUP BY YEAR(launch_date)
            ORDER BY LaunchYear
        """)
        
        if inactive_df is not None and not inactive_df.empty:
            st.write("**Inactive Satellites by Launch Year:**")
            st.dataframe(inactive_df, use_container_width=True)
            
            col1, col2 = st.columns([2, 1])
            with col1:
                cutoff_year = st.number_input("Delete inactive satellites launched before year:", 
                                             min_value=1950, max_value=2025, value=2000, step=1)
            
            with col2:
                st.write("")
                st.write("")
                if st.button("🗑️ Purge Satellites", type="primary"):
                    try:
                        result = call_procedure("sp_purge_inactive", [cutoff_year])
                        st.success(f"✅ Successfully purged inactive satellites launched before {cutoff_year}")
                        st.info("Check the Audit Log to see how many satellites were deleted.")
                        st.rerun()
                    except Exception as e:
                        error_message = str(e)
                        if ":" in error_message:
                            error_message = error_message.split(":")[-1].strip()
                        st.error(f"❌ {error_message}")
        else:
            st.info("No inactive satellites found in the database.")
    
    # TAB 2: Database Functions
    with tab2:
        st.subheader("📊 Database Functions Demo")
        st.write("Test custom functions: `fn_satellite_age` and `fn_is_active`")
        
        # Fetch satellites for function demo
        sats_df = run_query("SELECT sat_id, name FROM Satellite ORDER BY name LIMIT 20")
        
        if sats_df is not None and not sats_df.empty:
            sat_options = {f"{row['name']}": row['sat_id'] for _, row in sats_df.iterrows()}
            selected_sat = st.selectbox("Select Satellite", options=list(sat_options.keys()))
            sat_id = sat_options[selected_sat]
            
            if st.button("Run Functions"):
                try:
                    # Call fn_satellite_age and fn_is_active
                    result_df = run_query("""
                        SELECT 
                            s.name AS Satellite,
                            s.launch_date AS LaunchDate,
                            fn_satellite_age(%s) AS AgeYears,
                            fn_is_active(%s) AS IsActive,
                            st.name AS CurrentStatus
                        FROM Satellite s
                        JOIN Status st ON s.status_id = st.status_id
                        WHERE s.sat_id = %s
                    """, params=(sat_id, sat_id, sat_id))
                    
                    if result_df is not None and not result_df.empty:
                        st.success("✅ Function results:")
                        st.dataframe(result_df, use_container_width=True)
                        
                        is_active = result_df.iloc[0]['IsActive']
                        age = result_df.iloc[0]['AgeYears']
                        
                        if is_active == 1:
                            st.info(f"🟢 This satellite is **active** and has been operational for **{age} years**.")
                        else:
                            st.warning(f"🔴 This satellite is **not active** (age: {age} years).")
                except Exception as e:
                    st.error(f"❌ Error: {str(e)}")
        else:
            st.info("No satellites found for function demo.")

# ---------------------------------------------------------
# RUN SQL QUERY
# ---------------------------------------------------------
elif choice == "Run SQL Query":
    st.header("💻 Execute Custom SELECT Query")
    query = st.text_area("Enter SQL (SELECT-only recommended)", height=150)
    if st.button("Run"):
        if query.strip().lower().startswith("select"):
            df = run_query(query)
            if df is not None:
                st.dataframe(df)
        else:
            st.warning("Only SELECT queries allowed here for safety.")

# ---------------------------------------------------------
# AUDIT & TRIGGERS LOG (shows trigger results)
# ---------------------------------------------------------
elif choice == "Audit & Triggers Log":
    st.header("📜 Recent Audit Log Entries")
    df = run_query("SELECT * FROM vw_recent_activity;")
    if df is not None:
        st.dataframe(df)

    st.subheader("Maintenance Trigger Demo")
    st.write("Try inserting a high-severity maintenance entry via 'Record Maintenance' — "
             "you’ll see the corresponding trigger entry appear here automatically.")

# ---------------------------------------------------------
# ANALYTICS (charts using aggregation + window views)
# ---------------------------------------------------------
elif choice == "Analytics":
    st.header("📊 Analytics & Insights")
    
    tab1, tab2 = st.tabs(["Charts & Visualizations", "Complex Query Analysis"])
    
    # TAB 1: Charts
    with tab1:
        col1, col2 = st.columns(2)

        with col1:
            st.subheader("Satellites by Orbit Type")
            df = run_query("""
                SELECT o.name AS Orbit, COUNT(s.sat_id) AS Satellite_Count
                FROM Orbit o
                LEFT JOIN Satellite s ON s.orbit_id = o.orbit_id
                GROUP BY o.name;
            """)
            if df is not None:
                st.bar_chart(df.set_index("Orbit"))

        with col2:
            st.subheader("Satellites by Status")
            df2 = run_query("""
                SELECT st.name AS Status, COUNT(s.sat_id) AS Satellite_Count
                FROM Status st
                LEFT JOIN Satellite s ON s.status_id = st.status_id
                GROUP BY st.name;
            """)
            if df2 is not None:
                st.bar_chart(df2.set_index("Status"))

        st.subheader("Average Satellite Mass per Manufacturer")
        df3 = run_query("""
            SELECT man.name AS Manufacturer, ROUND(AVG(s.mass_kg), 2) AS Avg_Mass
            FROM Manufacturer man
            LEFT JOIN Satellite s ON man.manufacturer_id = s.manufacturer_id
            GROUP BY man.name;
        """)
        if df3 is not None:
            st.line_chart(df3.set_index("Manufacturer"))

        st.subheader("Satellite Launch Timeline (Ranked by Launch Date)")
        df4 = run_query("""
            SELECT name, launch_date, 
                   RANK() OVER (ORDER BY launch_date) AS Rank_By_Date
            FROM Satellite LIMIT 50;
        """)
        if df4 is not None:
            st.dataframe(df4)
    
    # TAB 2: Complex Query Analysis
    with tab2:
        st.subheader("Complex Query Analysis")
        analysis_type = st.selectbox(
            "Select Analysis Type",
            [
                "Satellites Above Average Mass",
                "Satellites Without Communication Links",
                "Active Satellites with Maintenance History",
                "Agencies Operating GEO Satellites",
                "Satellites by Manufacturer Rank",
                "Maintenance Operations by Severity"
            ]
        )
        
        if analysis_type == "Satellites Above Average Mass":
            df = run_query("""
                SELECT s.name AS Satellite, s.mass_kg AS Mass_kg, 
                       man.name AS Manufacturer, st.name AS Status
                FROM Satellite s
                JOIN Manufacturer man ON s.manufacturer_id = man.manufacturer_id
                JOIN Status st ON s.status_id = st.status_id
                WHERE s.mass_kg > (SELECT AVG(mass_kg) FROM Satellite)
                ORDER BY s.mass_kg DESC
            """)
            if df is not None and not df.empty:
                avg_mass = run_query("SELECT ROUND(AVG(mass_kg), 2) AS avg FROM Satellite")
                st.info(f"Average satellite mass: {avg_mass.iloc[0]['avg']} kg")
                st.dataframe(df, use_container_width=True)
            else:
                st.info("No data available")
        
        elif analysis_type == "Satellites Without Communication Links":
            df = run_query("""
                SELECT s.name AS Satellite, st.name AS Status, o.name AS Orbit
                FROM Satellite s
                JOIN Status st ON s.status_id = st.status_id
                JOIN Orbit o ON s.orbit_id = o.orbit_id
                WHERE s.sat_id NOT IN (SELECT sat_id FROM CommLink)
                ORDER BY s.name
            """)
            if df is not None and not df.empty:
                st.warning(f"⚠️ {len(df)} satellite(s) have no communication links")
                st.dataframe(df, use_container_width=True)
            else:
                st.success("✅ All satellites have communication links")
        
        elif analysis_type == "Active Satellites with Maintenance History":
            df = run_query("""
                SELECT s.name AS Satellite, COUNT(ml.log_id) AS MaintenanceEvents,
                       MAX(ml.event_date) AS LastMaintenance
                FROM Satellite s
                JOIN Status st ON s.status_id = st.status_id AND st.name='active'
                JOIN MaintenanceLog ml ON s.sat_id = ml.sat_id
                GROUP BY s.sat_id, s.name
                ORDER BY MaintenanceEvents DESC
            """)
            if df is not None and not df.empty:
                st.dataframe(df, use_container_width=True)
            else:
                st.info("No active satellites with maintenance history")
        
        elif analysis_type == "Agencies Operating GEO Satellites":
            df = run_query("""
                SELECT DISTINCT a.name AS Agency, a.country AS Country,
                       COUNT(DISTINCT sa.sat_id) AS GEO_Satellites
                FROM Agency a
                JOIN SatelliteAgency sa ON a.agency_id = sa.agency_id
                WHERE sa.sat_id IN (
                    SELECT sat_id FROM Satellite 
                    WHERE orbit_id = (SELECT orbit_id FROM Orbit WHERE name='GEO')
                )
                GROUP BY a.agency_id, a.name, a.country
                ORDER BY GEO_Satellites DESC
            """)
            if df is not None and not df.empty:
                st.dataframe(df, use_container_width=True)
            else:
                st.info("No agencies operating GEO satellites")
        
        elif analysis_type == "Satellites by Manufacturer Rank":
            df = run_query("""
                SELECT man.name AS Manufacturer,
                       COUNT(s.sat_id) AS SatelliteCount,
                       DENSE_RANK() OVER (ORDER BY COUNT(s.sat_id) DESC) AS ManufacturerRank
                FROM Manufacturer man
                LEFT JOIN Satellite s ON man.manufacturer_id = s.manufacturer_id
                GROUP BY man.manufacturer_id, man.name
                ORDER BY ManufacturerRank
            """)
            if df is not None and not df.empty:
                st.dataframe(df, use_container_width=True)
            else:
                st.info("No manufacturer data available")
        
        elif analysis_type == "Maintenance Operations by Severity":
            df = run_query("""
                SELECT severity AS Severity, COUNT(*) AS Operations,
                       ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM MaintenanceLog), 2) AS Percentage
                FROM MaintenanceLog
                GROUP BY severity
                ORDER BY FIELD(severity, 'high', 'medium', 'low')
            """)
            if df is not None and not df.empty:
                st.dataframe(df, use_container_width=True)
            else:
                st.info("No maintenance data available")

# ---------------------------------------------------------
# FOOTER
# ---------------------------------------------------------
st.markdown("---")
st.caption("Developed by Aditya Sharma — DBMS Course Project (Satellite Database, 2025)")
