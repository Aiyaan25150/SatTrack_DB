# 🛰️ Satellite Database Management System (DBMS Course Project)

### PES University — Department of Computer Science  
**Course:** Database Management Systems  
**Student:** Aditya Sharma — PES1UG23CS036  
**Semester:** 3  
**Project Type:** Academic (Full SQL + Streamlit Demonstration)

---

## 🎯 Project Overview

This project implements a **Satellite Database Management System** designed to store and manage real-world information about satellites, missions, agencies, manufacturers, and communication networks.

It demonstrates the **core principles of relational database design** and uses:
- **MySQL 8.0** for schema, triggers, procedures, views, and advanced queries  
- **Streamlit (Python)** for the interactive frontend  
- A dataset of **100+ satellites** generated synthetically for demonstration  

The system enforces relationships through **foreign keys**, ensures data integrity with **triggers**, and showcases **stored procedures, functions, views, and all kinds of joins** in an integrated environment.

---

## 🧱 Database Schema

The database `satdb` includes the following primary entities:

| Entity | Description |
|---------|--------------|
| `Satellite` | Stores details of each satellite |
| `Mission` | Launch missions with linked launch vehicles |
| `Manufacturer` | Organisation that built the satellite |
| `Agency` | Operating or owning agency |
| `GroundStation` | Communication station info |
| `CommLink` | Links between satellites and ground stations |
| `MaintenanceLog` | Service and maintenance history |
| `UserAccount` | Engineers/operators who make updates |
| `AuditLog` | Trigger-generated activity history |
| `Status`, `Orbit` | Lookup tables for classification |

---

## ⚙️ Technologies Used

| Component | Technology |
|------------|-------------|
| **Database** | MySQL 8.0 |
| **Frontend** | Streamlit (Python 3.10+) |
| **Language** | SQL, Python |
| **Visualization** | Streamlit Charts (Bar, Line, DataFrames) |

---

## 🧩 Files Included

| File | Purpose |
|------|----------|
| `create_satdb.sql` | Database schema with tables, constraints, and lookups |
| `create_triggers.sql` | Audit & validation triggers |
| `procedures.sql` | Stored procedures & functions |
| `views.sql` | Analytical and join-based views |
| `seed_data.sql` | Sample dataset (~100 satellites) |
| `complex_queries.sql` | 30+ showcase queries (joins, subqueries, window functions, DML ops) |
| `app.py` | Streamlit frontend for CRUD and analytics |
| `requirements.txt` | Python dependencies |
| `demo_scripts.sh` | Automated CLI demo builder |
| `README.md` | Documentation file (this one) |

---

## 🧠 Learning Outcomes Demonstrated

| SQL Concept | Demonstration |
|--------------|----------------|
| **Entity-Relationship Mapping** | Properly normalized schema with foreign keys |
| **Constraints & Integrity** | `ON DELETE CASCADE`, `ON UPDATE CASCADE`, and triggers |
| **Triggers** | `AFTER INSERT`, `AFTER UPDATE`, `AFTER DELETE`, and `BEFORE UPDATE` triggers |
| **Stored Procedures** | Business logic for satellite creation, maintenance logging, and ownership transfer |
| **User-Defined Functions** | `fn_satellite_age()` and `fn_is_active()` for derived computations |
| **Views** | Analytical, multi-join, and full outer join emulations |
| **Joins** | INNER, LEFT, RIGHT, FULL (UNION), CROSS, SELF, NATURAL |
| **Subqueries & Set Operations** | IN, EXISTS, INTERSECT/UNION equivalents |
| **Aggregations & Grouping** | COUNT, AVG, MAX, MIN, GROUP BY, HAVING |
| **Window Functions** | RANK(), DENSE_RANK(), cumulative SUM() |
| **Transactions & Auditing** | Trigger-based logging into `AuditLog` |
| **Frontend Integration** | Streamlit interface for CRUD + analytics |

---

## 🚀 Setup Instructions

### 1️⃣ Database Setup
```bash
mysql -u root -p
source create_satdb.sql;
source create_triggers.sql;
source procedures.sql;
source views.sql;
source seed_data.sql;
"# SatTrack_DB - Database Project Files" 
