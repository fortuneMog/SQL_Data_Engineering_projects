# SQL for Data Engineering — Course Overview & Setup
## Luke Barousse | FREE 27+ Hour Course
### Video: https://www.youtube.com/watch?v=ol9_NnC9-cc

---

## Course Sections & Approximate Timestamps

| Section | Topic | Approx. Time |
|---------|-------|--------------|
| 0️⃣ | Course Intro | 0:00 – ~0:19 |
| 1️⃣ | SQL Foundations | ~0:19 – ~4:30 |
| 1a | SELECT, FROM, WHERE, LIMIT, DISTINCT | ~0:19 |
| 1b | ORDER BY | ~0:45 |
| 1c | Comparison & Logical Operators | ~1:00 |
| 1d | Wildcards & Aliases | ~1:20 |
| 1e | Aggregate Functions & GROUP BY | ~1:45 |
| 1f | Terminal Basics & DuckDB Setup | ~2:15 |
| 1g | JOINs (LEFT, RIGHT, INNER, FULL OUTER) | ~2:45 |
| 1h | Query Execution Order & Optimization | ~3:30 |
| 2️⃣ | Production SQL | ~4:30 – ~10:30 |
| 2a | Data Types & Type Casting | ~4:30 |
| 2b | DDL / DML (CREATE, INSERT, UPDATE, DELETE) | ~5:00 |
| 2c | Subqueries & CTEs | ~5:45 |
| 2d | CASE Expressions & Conditional Logic | ~6:15 |
| 2e | Date Functions & Time Zone Handling | ~6:45 |
| 2f | Window Functions & Ranking | ~7:30 |
| 2g | Nested Data (Arrays, Structs, JSON) | ~8:30 |
| 2h | Text & NULL Handling Functions | ~9:15 |
| 3️⃣ | Project 1: EDA | ~10:30 – ~13:00 |
| 4️⃣ | Project 2: Data Warehouse & Mart Build | ~13:00 – ~27:00+ |

---

## Environment Setup

### Option A: Cloud (MotherDuck) — Recommended
1. Sign up FREE at https://motherduck.com
2. Open MotherDuck Studio in browser
3. Attach shared course database:
```sql
ATTACH 'md:_share/luke_barousse/6f86e8db-8c78-4b29-882d-32cfe6c14a02' AS course_db;
USE course_db;
```

### Option B: Local (DuckDB)
```bash
# Install DuckDB
# Mac:
brew install duckdb
# Windows: download from duckdb.org

# Launch DuckDB
duckdb

# OR connect to MotherDuck from CLI
export MOTHERDUCK_TOKEN=<your_token>
duckdb "md:"
```

---

## Dataset Structure (Star Schema)

```
job_postings_fact          ← Central fact table
    job_id (PK)
    job_title_short
    job_title
    job_location
    job_via
    job_schedule_type
    job_work_from_home
    search_location
    job_posted_date
    job_no_degree_mention
    job_health_insurance
    job_country
    salary_rate
    salary_year_avg
    salary_hour_avg
    company_id (FK → company_dim)

company_dim                ← Company dimension
    company_id (PK)
    name
    link
    link_google
    thumbnail

skills_dim                 ← Skills dimension
    skill_id (PK)
    skills
    type

skills_job_dim             ← Bridge table (many-to-many)
    job_id (FK → job_postings_fact)
    skill_id (FK → skills_dim)
```

---

## GitHub Repository
- Course Repo: https://github.com/lukebarousse/SQL_Data_Engineering_Course
- Project 1 (EDA): https://github.com/lukebarousse/SQL_Data_Engineering_Course/tree/main/Projects/1_EDA
- Project 2 (DW Build): https://github.com/lukebarousse/SQL_Data_Engineering_Course/tree/main/Projects/2_WH_Mart_Build

## Files in This Script Folder

| File | Content |
|------|---------|
| `00_Course_Overview_and_Setup.md` | This file — setup & dataset reference |
| `01_SQL_Foundations_Practice_and_Answers.sql` | Practice Qs + Answers for SQL Foundations |
| `02_Production_SQL_Practice_and_Answers.sql` | Practice Qs + Answers for Production SQL |
| `03_Project1_EDA_Solutions.sql` | Full Project 1 — EDA SQL scripts |
| `04_Project2_01_Create_Tables_DW.sql` | Project 2 Step 1 — Star schema DDL |
| `05_Project2_02_Load_Schema_DW.sql` | Project 2 Step 2 — Load from GCS |
| `06_Project2_03_Create_Flat_Mart.sql` | Project 2 Step 3 — Flat mart |
| `07_Project2_04_Create_Skills_Mart.sql` | Project 2 Step 4 — Skills time-series mart |
| `08_Project2_05_Create_Priority_Mart.sql` | Project 2 Step 5 — Priority mart |
| `09_Project2_06_Update_Priority_Mart.sql` | Project 2 Step 6 — MERGE incremental update |
| `10_Project2_07_Create_Company_Mart.sql` | Project 2 Step 7 — Company mart (optional) |
| `11_Project2_Master_Build_Script.sql` | Project 2 — Master orchestration script |
