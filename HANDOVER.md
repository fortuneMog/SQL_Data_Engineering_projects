# Project Handover — Cloud Data Engineering (Luke Barousse Bootcamp)

**Folder:** `CLOUD DATA ENGINEERING--youtube`
**Prepared:** 2026-07-11
**Owner:** FortuneM
**Status:** Active learning project — SQL for Data Engineering in progress

---

## 1. What this project is

This is a **self-study learning workspace** for Luke Barousse's *Data Engineer Bootcamp* — a free 27+ hour YouTube course covering SQL, Python, Cloud, Bash, AI, and Git/GitHub. The folder holds course notes, hand-written SQL practice, the full solution scripts for the two course projects, and screenshots of errors hit along the way.

It is **not** a production system. There is no application to run, no deployment, and (currently) no git repository initialised locally. The "pipeline" here is a teaching pipeline built in DuckDB / MotherDuck against a shared job-postings dataset.

- **Course video:** https://www.youtube.com/watch?v=ol9_NnC9-cc (video #10 in the playlist)
- **Playlist:** https://www.youtube.com/playlist?list=PLlbxSGAnPHwuG2R7gCj5m4ynHANk2dA_U
- **Course GitHub:** https://github.com/lukebarousse/SQL_Data_Engineering_Course

---

## 2. Folder structure

```
CLOUD DATA ENGINEERING--youtube/
├── HANDOVER.md                         ← this document
├── Screenshot 2026-07-06 112842.png    ← loose reference screenshot
│
├── AI/                                 ← course notes + full reference SQL scripts
│   ├── Data_Engineer_Bootcamp_Luke_Barousse.md   ← master course overview / index
│   └── Script/                         ← 12 reference files (notes + solutions)
│       ├── 00_Course_Overview_and_Setup.md
│       ├── 01_SQL_Foundations_Practice_and_Answers.sql
│       ├── 02_Production_SQL_Practice_and_Answers.sql
│       ├── 03_Project1_EDA_Solutions.sql
│       ├── 04_Project2_01_Create_Tables_DW.sql
│       ├── 05_Project2_02_Load_Schema_DW.sql
│       ├── 06_Project2_03_Create_Flat_Mart.sql
│       ├── 07_Project2_04_Create_Skills_Mart.sql
│       ├── 08_Project2_05_Create_Priority_Mart.sql
│       ├── 09_Project2_06_Update_Priority_Mart.sql
│       ├── 10_Project2_07_Create_Company_Mart.sql
│       └── 11_Project2_Master_Build_Script.sql
│
├── SQL_Data_Engineering/               ← the actual hands-on / working files
│   ├── 1_EDA/                          ← Project 1 work (own queries + write-ups)
│   │   ├── 01_top_demand_skills.SQL
│   │   ├── 02_top_paying_skill.SQL
│   │   ├── 03_optimal_skills.SQL
│   │   └── README.MD                   ← currently EMPTY (to fill)
│   └── Lessons 1.9/                    ← lesson-along working files
│       ├── 1.9_VsCode_Intro.SQL
│       └── 1.20 join.SQL
│
├── errors/                             ← screenshots of errors + reference frames
│   ├── Screenshot 2026-07-06 145912.png
│   ├── Screenshot 2026-07-06 145945.png
│   └── New folder/
│       ├── Screenshot 2026-07-06 165929.png
│       └── Screenshot 2026-07-06 165952.png
│
└── git cheat sheet/                    ← reference images
    ├── Bash vs powersheel.png
    ├── defaults.png
    └── Screenshot 2026-07-06 114909.png
```

**Two parallel tracks to understand:**

1. **`AI/Script/`** — the *reference / answer key*. Complete, working, heavily-commented scripts (course solutions plus notes). Treat as read-only source of truth.
2. **`SQL_Data_Engineering/`** — Fortune's *own hands-on work*, written while following along. This is where active practice lives, and where some in-progress / broken queries are (see §6).

---

## 3. The dataset (star schema)

Everything queries a shared job-postings dataset (real job-posting data 2023–mid-2025, sourced via SerpApi), modelled as a star schema:

| Table | Role | Key columns |
|-------|------|-------------|
| `job_postings_fact` | Fact | `job_id` (PK), `company_id` (FK), `job_title_short`, `job_title`, `job_location`, `job_work_from_home`, `salary_year_avg`, `job_posted_date`, `job_country` |
| `company_dim` | Dimension | `company_id` (PK), `name`, `link`, `thumbnail` |
| `skills_dim` | Dimension | `skill_id` (PK), `skills`, `type` |
| `skills_job_dim` | Bridge (many-to-many) | `job_id` (FK), `skill_id` (FK) |

---

## 4. Environment & how to run

The course uses **DuckDB** (local) and/or **MotherDuck** (cloud DuckDB). SQL is run from VS Code with SQL sent to a DuckDB terminal (via Shift+Enter), or from the `duckdb` CLI.

**Cloud (MotherDuck) — recommended:**
```sql
ATTACH 'md:_share/luke_barousse/6f86e8db-8c78-4b29-882d-32cfe6c14a02' AS course_db;
USE course_db;
```

**Local (DuckDB CLI):**
```bash
# Windows: download the duckdb binary from duckdb.org, then:
duckdb                       # launch
# or connect to MotherDuck:
export MOTHERDUCK_TOKEN=<your_token>
duckdb "md:"
```

**Run Project 2 end-to-end** (rebuilds the whole warehouse + marts):
```bash
# Local file DB:
duckdb dw_marts.duckdb -c ".read 11_Project2_Master_Build_Script.sql"

# MotherDuck:
export MOTHERDUCK_TOKEN=<your_token>
duckdb "md:dw_marts" -c ".read 11_Project2_Master_Build_Script.sql"
```

> Note: the master script references CSVs loaded from Google Cloud Storage in Stage 2. An internet connection is needed for the load step.

---

## 5. Where the work stands

### Course progress
- **SQL Foundations** (Section 1) — worked through; lesson files in `SQL_Data_Engineering/Lessons 1.9/`. Reached ~Lesson 1.20 (joins). The screenshots show the learner at ~4:05 of the video (Ch.1 VS Code intro / DuckDB setup).
- **Project 1 (EDA)** — actively in progress. Three analysis queries written and working, with detailed result write-ups embedded as comments:
  - `01_top_demand_skills.SQL` — top 10 in-demand skills for remote Data Engineers (SQL & Python lead at ~29k postings each). ✅ Complete with results.
  - `02_top_paying_skill.SQL` — top 25 highest-paying skills by median salary (Rust $210k, Terraform/Golang $184k). ✅ Complete with results.
  - `03_optimal_skills.SQL` — optimal skills balancing demand × salary (log-weighted score). ✅ Query written; no results block captured yet.
  - `1_EDA/README.MD` — **empty**, needs writing.
- **Project 2 (Data Warehouse & Marts)** — reference solutions present in `AI/Script/` (steps 01–07 + master orchestration). Not yet independently reproduced in `SQL_Data_Engineering/`.

### Reference material complete
The `AI/` folder is a solid, self-contained study pack: a master course index and 12 annotated scripts covering both projects end-to-end.

---

## 6. Known issues & gotchas

1. **`Lessons 1.9/1.20 join.SQL` contains broken / draft queries** — deliberately mid-practice. Specifically:
   - A `SELECT ... FROM job_postings_fact` with a trailing comma before `FROM` (line ~5) — invalid.
   - A join referencing `skill_job_dim` (should be `skills_job_dim`) and an alias mismatch (`cd.company_id` used where `SK`/`sd` are the aliases in scope).
   - A dangling `SELECT DISTINCT FROM;` at the end.
   These are learning scratch, not finished queries — fix as an exercise or ignore.

2. **The `errors/` folder documents a real gotcha:** SQL was accidentally typed/pasted into the **bash** terminal instead of the **DuckDB** terminal, producing `bash: /c/Users/FORTUNE: Is a directory`. The fix (shown in the reference frame) is to run SQL inside a DuckDB session (`duckdb`) or send it to the DuckDB terminal with **Shift+Enter** in VS Code — not the plain bash prompt.

3. **`1_EDA/README.MD` is empty** — Project 1 needs a write-up to be portfolio-ready.

4. **No local git repo.** The folder is synced via OneDrive but is not version-controlled. See §7.

5. **OneDrive path with spaces & special chars** — the folder name contains spaces and `--`; always quote paths in the terminal.

6. **File extensions are mixed case** (`.SQL`, `.MD`) — harmless on Windows, but be aware if the work ever moves to a case-sensitive system or Linux CI.

---

## 7. Recommended next steps

To continue or hand this off cleanly:

1. **Finish Project 1:** capture the results block for `03_optimal_skills.SQL` and write `1_EDA/README.MD` (question → approach → findings → screenshots) so it's portfolio-ready.
2. **Clean up `1.20 join.SQL`** — correct the table name (`skills_job_dim`), fix aliases, and remove the dangling statement, or move scratch queries to a clearly-named `scratch.sql`.
3. **Reproduce Project 2 hands-on** — run `11_Project2_Master_Build_Script.sql` against MotherDuck/DuckDB and re-create the marts in `SQL_Data_Engineering/` rather than only relying on the `AI/Script/` answer key.
4. **Initialise git** and push to GitHub for a portfolio:
   ```bash
   cd "CLOUD DATA ENGINEERING--youtube"
   git init
   printf "*.duckdb\n*.wal\n.env\nMOTHERDUCK_TOKEN\n" > .gitignore
   git add . && git commit -m "Initial commit: Data Engineer bootcamp work"
   ```
5. **Keep the MotherDuck token out of version control** — use an env var / `.env`, never commit it.

---

## 8. Quick reference — file-by-file

| File | Purpose | State |
|------|---------|-------|
| `AI/Data_Engineer_Bootcamp_Luke_Barousse.md` | Master course overview, tools, projects, objectives | Reference — complete |
| `AI/Script/00_Course_Overview_and_Setup.md` | Setup, timestamps, dataset schema, file index | Reference — complete |
| `AI/Script/01_SQL_Foundations_Practice_and_Answers.sql` | Foundations practice + answers (398 lines) | Reference |
| `AI/Script/02_Production_SQL_Practice_and_Answers.sql` | Production SQL practice + answers (561 lines) | Reference |
| `AI/Script/03_Project1_EDA_Solutions.sql` | Project 1 EDA full solutions | Reference |
| `AI/Script/04–10_Project2_*.sql` | Project 2 build steps (DDL → load → 5 marts) | Reference |
| `AI/Script/11_Project2_Master_Build_Script.sql` | One-shot orchestration of the whole Project 2 pipeline | Reference |
| `SQL_Data_Engineering/1_EDA/01_top_demand_skills.SQL` | Own EDA: in-demand skills | ✅ Working + results |
| `SQL_Data_Engineering/1_EDA/02_top_paying_skill.SQL` | Own EDA: top-paying skills | ✅ Working + results |
| `SQL_Data_Engineering/1_EDA/03_optimal_skills.SQL` | Own EDA: optimal skills (demand × salary) | ✅ Query done, no results yet |
| `SQL_Data_Engineering/1_EDA/README.MD` | Project 1 write-up | ⚠️ Empty |
| `SQL_Data_Engineering/Lessons 1.9/1.9_VsCode_Intro.SQL` | First DuckDB/VS Code test queries | Scratch |
| `SQL_Data_Engineering/Lessons 1.9/1.20 join.SQL` | Join practice | ⚠️ Contains broken drafts |
| `errors/` | Screenshots of the bash-vs-DuckDB terminal error + reference frames | Reference |
| `git cheat sheet/` | Bash vs PowerShell, defaults, git reference images | Reference |

---

*Handover prepared by Claude (Cowork) on 2026-07-11.*
