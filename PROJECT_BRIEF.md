# Final Project Brief — Student Performance & Academic Analytics System (R Programming)

> **Purpose of this Document:** Complete team onboarding, architecture blueprint, GitHub workflow, individual member tasklists, presentation plan, and master submission checklist for our 4-member R Programming final project.

---

## 1. Project Overview & Challenge Objective

We are building a **complete, menu-driven Student Performance & Academic Analytics System** from scratch in **R** (compatible with **VS Code** for daily coding and **RStudio** for `.Rproj`, screenshots, and live demo).

### Core System Requirements
- Manage an in-memory `data.frame` named **`student_records`** with **10 distinct columns**.
- **Must initialize with 0 pre-defined records** (an empty `data.frame` with 0 rows on startup).
- Persist records to and from a local CSV file (`data/student_records.csv`) using `write.csv()` and `read.csv()`.
- Implement full **CRUD** (Create, Read, Update, Delete), **Search/Filter** (`dplyr::filter`), **Descriptive Statistical Analysis** (overall & per-program), and **2 `ggplot2` Data Visualizations** saved as high-resolution PNG files in `plots/`.
- Built using **Base R** + **`tidyverse`** (`dplyr` and `ggplot2`).

---

## 2. Data Model Specification (`student_records` — 10 Columns)

All 4 members **must follow these exact column names, data types, and validation rules** so every module integrates seamlessly.

| Col # | Column Name | R Data Type | Description & Validation Rules |
| :---: | :--- | :--- | :--- |
| 1 | `StudentId` | `integer` | Unique student identifier (**auto-increment starting at `2026001`**) |
| 2 | `FullName` | `character` | Student's full name (**non-empty string**, trimmed) |
| 3 | `Program` | `character` | Degree program (e.g., **`BSIT`**, **`BSCS`**, **`BSIS`**) |
| 4 | `YearLevel` | `integer` | Academic year level (**integer `1` to `4`**) |
| 5 | `MidtermGrade` | `numeric` | Midterm exam/class standing score (**`0.00` to `100.00`**) |
| 6 | `FinalExamGrade` | `numeric` | Final exam/project score (**`0.00` to `100.00`**) |
| 7 | `AttendanceRate` | `numeric` | Class attendance percentage (**`0.0` to `100.0`**) |
| 8 | `FinalAverage` | `numeric` | **Auto-computed:** `(MidtermGrade * 0.40) + (FinalExamGrade * 0.60)` |
| 9 | `Remarks` | `character` | **Auto-computed:** `"Passed"` if `FinalAverage >= 75.00`, else `"Failed"` |
| 10 | `DateRecorded` | `Date` | **Auto-computed:** Date encoded (`Sys.Date()`) |

---

## 3. Modular Architecture & Folder Structure

Instead of putting all code into one giant script, we use a **modular structure** (similar to OOP separation of concerns). `main.R` acts as the entry point/controller: it loads each member's module via `source()` and dispatches menu choices using `switch()`.

### Repository Directory Layout
```text
StudentAnalytics/
├── StudentAnalytics.Rproj       # RStudio Project file (Required for submission)
├── .gitignore                   # Ignore .Rhistory, .RData, .Rproj.user/, etc.
├── PROJECT_BRIEF.md             # This team guide
├── main.R                       # Lead: Menu loop (switch) + module integration
├── R/
│   ├── storage.R                # Lead: 10-col empty schema + CSV save/load
│   ├── validation.R             # Dev 2: Input validators + auto-ID & grade helpers
│   ├── crud.R                   # Dev 1: Full CRUD (Create, Read, Update, Delete)
│   ├── search_filter.R          # Dev 2: Search & Filter using dplyr::filter()
│   └── analytics_plots.R        # QA & Analyst: Summary stats + ggplot2 PNGs
├── data/
│   └── student_records.csv      # Exported CSV file (generated at runtime)
└── plots/
    ├── pass_fail_by_program.png # Bar Chart: Passed vs. Failed by Program
    └── attendance_vs_grade.png  # Scatter Plot + Trendline: Attendance vs. FinalAverage
```

### Important R Integration Rule (Read Before Coding!)
In R, `data.frame` objects are **passed by value (copy-on-modify)**—modifying `df` inside a function does **not** change `student_records` in `main.R` unless you return it.
- **Any function that modifies records** (`add_student`, `update_student_grades`, `delete_student`, `load_from_csv`) **MUST `return(df)`**.
- **Read-only functions** (`view_all_students`, `search_filter_students`, `show_summary_stats`, `generate_plots`) print output / save plots and do not need to modify `student_records`.

### Agreed Function Contracts (Interface Between Modules)

| File | Owner | Required Function Signatures | Return Value |
| :--- | :--- | :--- | :--- |
| `R/storage.R` | Lead | `init_student_records()` | Empty 10-col `data.frame` (0 rows) |
| `R/storage.R` | Lead | `save_to_csv(df, filepath = "data/student_records.csv")` | Invisible `TRUE`/`FALSE` |
| `R/storage.R` | Lead | `load_from_csv(filepath = "data/student_records.csv")` | Loaded `data.frame` (with proper column types, esp. `Date` & `integer`) |
| `R/storage.R` | Lead | `handle_csv_menu(df)` | `data.frame` (updated if loaded, unchanged if saved) |
| `R/validation.R` | Dev 2 | `get_non_empty_string(prompt)`, `get_valid_program(prompt)`, `get_valid_integer(prompt, min_val, max_val)`, `get_valid_numeric(prompt, min_val, max_val)` | Validated user input (`character`, `integer`, or `numeric`) |
| `R/validation.R` | Dev 2 | `generate_next_id(df)`, `compute_final_average(midterm, final_exam)`, `compute_remarks(final_avg)` | Next `StudentId` (`integer`), rounded `FinalAverage` (`numeric`), `"Passed"`/`"Failed"` |
| `R/crud.R` | Dev 1 | `add_student(df)` | Updated `data.frame` with new row appended |
| `R/crud.R` | Dev 1 | `view_all_students(df)` | Prints formatted table (or empty notice) |
| `R/crud.R` | Dev 1 | `update_student_grades(df)` | Updated `data.frame` with recalculated `FinalAverage` & `Remarks` |
| `R/crud.R` | Dev 1 | `delete_student(df)` | Updated `data.frame` with target row removed |
| `R/search_filter.R` | Dev 2 | `search_filter_students(df)` | Prints filtered rows using `dplyr::filter()` |
| `R/analytics_plots.R` | QA & Analyst | `show_summary_stats(df)` | Prints overall & per-program stats table |
| `R/analytics_plots.R` | QA & Analyst | `generate_plots(df)` | Displays & saves 2 high-res PNG plots in `plots/` |

---

## 4. Team Roles & Contribution Matrix (4 Members — 25% Each)

All 4 members actively code, test, document, and present live in RStudio.

| # | Member Name & Student No. | Role (on Paper) | Assigned R File(s) | Contribution |
| :-: | :--- | :--- | :--- | :---: |
| 1 | `[Lead Name]` (`202X-XXXXX`) | **Project Lead** | `main.R`, `R/storage.R` | **25%** |
| 2 | `[Dev 1 Name]` (`202X-XXXXX`) | **Developer 1** | `R/crud.R` | **25%** |
| 3 | `[Dev 2 Name]` (`202X-XXXXX`) | **Developer 2** | `R/validation.R`, `R/search_filter.R` | **25%** |
| 4 | `[QA Name]` (`202X-XXXXX`) | **QA & Data Analyst** | `R/analytics_plots.R` | **25%** |
| | **TOTAL** | **All Members** | **Code, Testing, Docs & Live Demo** | **100%** |

> **What does the QA & Data Analyst role cover?**
> In a 4-member team, the QA Lead also owns the **Analytics & Visualization** coding module (`R/analytics_plots.R` — descriptive statistics + the 2 `ggplot2` charts + 2–3 sentence chart interpretations), in addition to **reviewing Pull Requests on GitHub**, running end-to-end testing with 8+ records, and compiling screenshots & final documentation.

### Development Order & Module Dependency Graph

Because the agreed 10-column schema and function signatures are already locked above, the team can work in **4 waves** without blocking each other:

```mermaid
flowchart LR
    subgraph W1["Wave 1: Foundation"]
        S["R/storage.R (Lead)"]
        V["R/validation.R (Dev 2)"]
    end

    subgraph W2["Wave 2: Core Modules (Parallel)"]
        C["R/crud.R (Dev 1)"]
        F["R/search_filter.R (Dev 2)"]
        A["R/analytics_plots.R (QA)"]
    end

    subgraph W3["Wave 3: Integration"]
        M["main.R (Lead)"]
    end

    subgraph W4["Wave 4: QA & Delivery"]
        E["E2E Test, Screenshots & Demo (All)"]
    end

    S --> C
    S --> F
    S --> A
    S --> M
    V --> C
    V --> F
    C --> M
    F --> M
    A --> M
    M --> E
```

1. **Wave 1 — Foundation:** **Lead** sets up the repo + merges `R/storage.R` (`init_student_records()` & CSV save/load), while **Dev 2** builds and merges `R/validation.R` early so **Dev 1** can immediately call the real validators and grade helpers. *(Meanwhile, **QA** can already draft `R/analytics_plots.R` using a temporary 8-row local test `data.frame`, and **Dev 1** can draft `R/crud.R` against the agreed helper signatures.)*
2. **Wave 2 — Core Modules in Parallel:** Everyone pulls the updated `main` into their `LastNameFirst` branch and finishes `R/crud.R` (Dev 1), `R/search_filter.R` (Dev 2), and `R/analytics_plots.R` (QA) simultaneously.
3. **Wave 3 — Integration & PR Reviews:** PRs are reviewed and merged into `main`, **Lead** wires all 5 modules into `main.R`, and the team captures the required **Merge Conflict resolution** screenshot.
4. **Wave 4 — E2E Testing & Delivery:** Everyone pulls final `main`; **QA** runs full end-to-end testing in RStudio from 0 rows with 8+ records, captures uncropped screenshots, writes chart interpretations, and the group records the 5–8 minute live demo.

---

## 5. Individual Member Tasklists

### Member 1 — Project Lead (`main.R` & `R/storage.R`)
**Responsibilities:** Project/repo setup, data schema, CSV persistence, menu controller, GitHub branch/PR management, and final integration.

- [ ] **Repo & RStudio Setup:**
  - [ ] Initialize GitHub repository with `main` branch and invite all 3 groupmates.
  - [ ] Create RStudio Project (`.Rproj`), `.gitignore`, and folders (`R/`, `data/`, `plots/`).
  - [ ] Add placeholder stub files in `R/` (optional) or commit the initial `PROJECT_BRIEF.md` and `.gitignore` to `main`.
- [ ] **Build `R/storage.R`:**
  - [ ] Implement `init_student_records()` returning the exact 10-column empty `data.frame` (0 rows, `stringsAsFactors = FALSE`, `DateRecorded = as.Date(character())`).
  - [ ] Implement `save_to_csv(df, filepath = "data/student_records.csv")` using `write.csv(..., row.names = FALSE)` (auto-create `data/` directory if missing).
  - [ ] Implement `load_from_csv(filepath = "data/student_records.csv")` using `read.csv(..., stringsAsFactors = FALSE)` and cast types cleanly (`as.integer` for `StudentId`/`YearLevel`, `as.numeric` for grades/attendance/average, `as.Date` for `DateRecorded`). Handle missing file gracefully.
  - [ ] Implement `handle_csv_menu(df)` sub-menu (1 = Save to CSV, 2 = Load from CSV, 0 = Back).
- [ ] **Build `main.R`:**
  - [ ] Load `dplyr` and `ggplot2`, then `source()` all 5 files in `R/` (source `R/validation.R` before `R/crud.R`).
  - [ ] Initialize `student_records <- init_student_records()` and display initial 0-row confirmation.
  - [ ] Build interactive `repeat` / `while` console menu using `readline()` and `switch()` covering all 8 actions + Exit (`0`).
- [ ] **GitHub Lead Duties:**
  - [ ] Review & approve **QA's PR** (`R/analytics_plots.R`).
  - [ ] Merge all PRs into `main` **only after QA approval**.
  - [ ] Coordinate and screenshot the **Merge Conflict resolution** requirement.

---

### Member 2 — Developer 1 (`R/crud.R`)
**Responsibilities:** Complete CRUD operations (Create, Read, Update Grades, Delete) reusing Dev 2's validation and computation helpers from `R/validation.R`.

- [ ] **Create (`add_student(df)`):**
  - [ ] Prompt user using Dev 2's validators (`get_non_empty_string`, `get_valid_program`, `get_valid_integer`, `get_valid_numeric`).
  - [ ] Use `generate_next_id(df)`, `compute_final_average()`, `compute_remarks()`, and `Sys.Date()` to populate auto-computed fields.
  - [ ] Construct a 1-row `data.frame`, append via `rbind(df, new_row)`, print confirmation (showing generated `StudentId`, `FinalAverage`, and `Remarks`), and **`return(df)`**.
- [ ] **Read (`view_all_students(df)`):**
  - [ ] If `nrow(df) == 0`, print `"No student records found."`; otherwise print all records cleanly with total row count.
- [ ] **Update (`update_student_grades(df)`):**
  - [ ] Handle empty dataset (`nrow(df) == 0`).
  - [ ] Prompt for `StudentId` to update; validate that the ID exists in `df$StudentId`.
  - [ ] Display current student details, then prompt for new `MidtermGrade` (`0–100`) and new `FinalExamGrade` (`0–100`) via `get_valid_numeric()`.
  - [ ] **Auto-recalculate** `FinalAverage` via `compute_final_average()` and `Remarks` via `compute_remarks()`.
  - [ ] Print updated record confirmation and **`return(df)`**.
- [ ] **Delete (`delete_student(df)`):**
  - [ ] Handle empty dataset (`nrow(df) == 0`).
  - [ ] Prompt for `StudentId` to delete; validate that the ID exists.
  - [ ] Show the matched student's name/ID and ask for confirmation (`Y/N`).
  - [ ] Remove the row (`df <- df[df$StudentId != target_id, ]`, reset row names `rownames(df) <- NULL`), print confirmation, and **`return(df)`**.
- [ ] **GitHub:** Push work on branch `LastNameFirst`, open PR to `main`, address QA review comments.

---

### Member 3 — Developer 2 (`R/validation.R` & `R/search_filter.R`)
**Responsibilities:** Shared input validation & grade computation helpers (`R/validation.R`), plus Search/Filter using `dplyr::filter()` (`R/search_filter.R`).

- [ ] **Input Validation Helpers (`R/validation.R`):**
  - [ ] `get_non_empty_string(prompt)`: loops until user enters a non-blank string (`nzchar(trimws(x))`).
  - [ ] `get_valid_program(prompt)`: accepts valid degree programs (e.g., `BSIT`, `BSCS`, `BSIS` — normalize with `toupper(trimws(x))`).
  - [ ] `get_valid_integer(prompt, min_val, max_val)`: validates `YearLevel` (`1` to `4`), rejects text/decimals/out-of-range values.
  - [ ] `get_valid_numeric(prompt, min_val, max_val)`: validates `MidtermGrade` (`0–100`), `FinalExamGrade` (`0–100`), and `AttendanceRate` (`0–100`).
- [ ] **Auto-ID & Computed Field Helpers (`R/validation.R`):**
  - [ ] `generate_next_id(df)`: returns `2026001L` if `nrow(df) == 0`, else `max(df$StudentId) + 1L`.
  - [ ] `compute_final_average(midterm, final_exam)`: returns `round((midterm * 0.40) + (final_exam * 0.60), 2)`.
  - [ ] `compute_remarks(final_avg)`: returns `ifelse(final_avg >= 75.00, "Passed", "Failed")`.
- [ ] **Search / Filter (`R/search_filter.R` — `search_filter_students(df)`):**
  - [ ] Handle empty dataset (`nrow(df) == 0`).
  - [ ] Provide a filter sub-menu:
    - [ ] Filter by **`Program`** (e.g., `BSIT`, `BSCS`, `BSIS`) using **`dplyr::filter(df, Program == target_program)`**.
    - [ ] Filter by **`Remarks`** (`Passed` or `Failed`) using **`dplyr::filter(df, Remarks == target_remarks)`**.
    - [ ] *(Optional bonus)* Combined filter by both `Program` AND `Remarks`, or search by `StudentId`/`FullName`.
  - [ ] Display matching rows (or `"No matching records found."`).
- [ ] **GitHub:** Push work on branch `LastNameFirst`, open PR to `main`, address QA review comments.

---

### Member 4 — QA & Data Analyst (`R/analytics_plots.R` + QA & Docs)
**Responsibilities:** Descriptive statistics module, `ggplot2` visualizations, PR code reviews, end-to-end testing, screenshots, and final document compilation.

- [ ] **Descriptive Statistics (`show_summary_stats(df)`):**
  - [ ] Handle empty dataset (and note `sd()` returns `NA` if only 1 row exists).
  - [ ] Compute and display **Overall Statistics**:
    - [ ] Total Students (`n()`)
    - [ ] Mean `FinalAverage` (`mean()`)
    - [ ] Median `FinalAverage` (`median()`)
    - [ ] Standard Deviation (`sd()`)
    - [ ] Highest & Lowest `FinalAverage` (`max()`, `min()`)
    - [ ] Passing Rate (`%`) = `mean(Remarks == "Passed") * 100`
  - [ ] Compute and display **Per-Program Statistics** (`df %>% group_by(Program) %>% summarise(...)`) with the same metrics.
- [ ] **Data Visualizations (`generate_plots(df)`):**
  - [ ] Handle empty dataset; ensure `plots/` folder exists (`dir.create("plots", showWarnings = FALSE)`).
  - [ ] **Plot 1 — Bar Chart (`plots/pass_fail_by_program.png`):**
    - [ ] Passed vs. Failed counts grouped by `Program` (`geom_bar(position = "dodge")` or `geom_col()`).
    - [ ] Clear title, axis labels, legend, clean theme (`theme_minimal()`).
    - [ ] Display in Plots pane (`print(p1)`) AND save high-res PNG (`ggsave(..., dpi = 300)`).
  - [ ] **Plot 2 — Scatter Plot with Trendline (`plots/attendance_vs_grade.png`):**
    - [ ] `AttendanceRate` (x-axis) vs. `FinalAverage` (y-axis) with `geom_point()` + regression trendline `geom_smooth(method = "lm", se = TRUE)`.
    - [ ] Clear title, axis labels, clean theme.
    - [ ] Display in Plots pane (`print(p2)`) AND save high-res PNG (`ggsave(..., dpi = 300)`).
- [ ] **QA Code Review & End-to-End Testing:**
  - [ ] Review PRs from **Lead**, **Dev 1**, and **Dev 2** on GitHub before Lead merges (check naming, validation, edge cases, no crashes on bad input).
  - [ ] Test the integrated system in **RStudio** from scratch with **at least 8 student records** spread across **BSIT, BSCS, and BSIS** (include both Passed and Failed students so charts and filters look meaningful).
  - [ ] Verify every CRUD operation, auto-recalculation on Update, CSV export/re-import, stats math, and PNG exports.
- [ ] **Documentation & Analytical Interpretations:**
  - [ ] Write the **2–3 sentence analytical interpretation** for Plot 1 (Pass/Fail distribution across programs).
  - [ ] Write the **2–3 sentence analytical interpretation** for Plot 2 (relationship between AttendanceRate and FinalAverage).
  - [ ] Compile all uncropped RStudio screenshots, source code listings, GitHub screenshots, and video link into the final `.docx`/`.pdf`.

---

## 6. GitHub Collaboration & PR Review Workflow

### Branching Rules (Matches Rubric Requirement)
- **`main`**: Protected/stable integration branch. Never push broken code directly to `main`.
- **Member Branches (`LastNameFirst`)**: Each member works on their own branch named after themselves (e.g., `DelaCruzJuan`, `SantosMaria`) to satisfy the rubric's `main` and `LastNameFirst` branch requirement.

### Pull Request & Approval Flow
1. Pull the latest `main`: `git checkout main` → `git pull origin main`
2. Switch to your branch: `git checkout -b LastNameFirst` (or `git checkout LastNameFirst`)
3. Code and test your assigned file in `R/`.
4. Commit and push:
   ```bash
   git add .
   git commit -m "feat: implement crud module"
   git push -u origin LastNameFirst
   ```
5. Open a **Pull Request (PR)** into `main` on GitHub.
6. **Review Gate:**
   - PRs from **Dev 1**, **Dev 2**, and **Lead** → **QA reviews & approves** → **Lead merges**.
   - PR from **QA** → **Lead reviews & approves** → **Lead merges**.

### How to Capture the Required "Merge Conflict Resolution" Screenshot
Because our modules are in separate files, conflicts won't happen often by accident. To fulfill the rubric requirement cleanly:
1. Have **two members** (e.g., Dev 1 and Dev 2) both edit the same section of `main.R` (such as adding their `source()` line or a comment header) on their branches.
2. Merge the first PR into `main`.
3. Open the second PR — GitHub will show **"This branch has conflicts that must be resolved."**
4. Screenshot the conflict, resolve it cleanly (keeping both changes), commit the resolution, and screenshot the resolved merge!

---

## 7. Quick Environment Setup (VS Code + RStudio)

1. **Install R** from CRAN: https://cran.r-project.org/bin/windows/base/
2. **Install RStudio Desktop** (required for `.Rproj`, screenshots, and live demo): https://posit.co/download/rstudio-desktop/
3. **Install Required R Packages** (run once in R / RStudio console):
   ```r
   install.packages(c("dplyr", "ggplot2", "languageserver", "httpgd"))
   ```
4. *(Optional — VS Code Setup)* Install the **R** extension by `REditorSupport`, then add to VS Code `settings.json` (adjust `R-4.x.x` to your installed version):
   ```json
   {
     "r.rpath.windows": "C:\\Program Files\\R\\R-4.6.2\\bin\\R.exe",
     "r.rterm.windows": "C:\\Program Files\\R\\R-4.6.2\\bin\\R.exe",
     "r.plot.useHttpgd": true,
     "r.sessionWatcher": true,
     "r.alwaysUseActiveTerminal": false
   }
   ```

---

## 8. Video Presentation Plan (5–8 Minutes Total)

### Presentation Rules
- **Duration:** **5 to 8 minutes** (strictly within range).
- **Format:** Screen-recorded **MP4 or MOV**, minimum **720p HD**, clear audio + **webcam overlay** (or speaker introduction).
- **All-Member Participation:** **Every member must actively speak and demonstrate their assigned module(s) live in RStudio.**
- **Submission:** Upload to **Google Drive, YouTube (Unlisted), or MS Stream**, set permissions to **"Anyone with the link can view"**, paste clickable URL on the Cover Page & submission section, and attach a **screenshot of the group presenting**.

### Suggested 7-Minute Script & Speaker Flow

| Time | Segment | Speaker | What to Show Live in RStudio |
| :---: | :--- | :--- | :--- |
| **0:00–1:30** | **(a) Intro + Architecture + Empty Dataset & CSV** | **Lead** | Group intro, RStudio directory (`.Rproj`, `main.R`, `R/`, `data/`, `plots/`), 10-column schema in `storage.R`, `main.R` `switch()` menu, run app showing **0-row empty dataset**, demo **Save/Load CSV**. |
| **1:30–3:15** | **(b & c) Full CRUD Walkthrough + Demo** | **Dev 1** | Quick walkthrough of `R/crud.R`, live demo of **Add Student**, **View All Records**, **Update Grades** (showing auto-recalculated `FinalAverage` & `Remarks`), and **Delete Record**. |
| **3:15–4:45** | **(b & c) Validation & Search/Filter Walkthrough + Demo** | **Dev 2** | Quick walkthrough of `R/validation.R` (input guards, auto-ID, grade formula) & `R/search_filter.R` (`dplyr::filter`), live demo of **invalid input handling** and **Filter by Program & Remarks**. |
| **4:45–6:45** | **(b, c & d) Stats, `ggplot2` Charts & Key Insights** | **QA & Analyst** | Quick walkthrough of `R/analytics_plots.R`, live demo of **Descriptive Statistics**, generate & open both **`ggplot2` charts**, share key analytical insights & wrap up. |

---

## 9. Master Project Checklist (Kickoff to Submission)

### Phase 1 — Setup & Kickoff
- [ ] GitHub repo created (`main` branch + all 4 members added as collaborators).
- [ ] RStudio Project (`.Rproj`), `.gitignore`, `R/`, `data/`, `plots/` committed to `main`.
- [ ] All 4 members have R, RStudio, `dplyr`, and `ggplot2` installed and working.

### Phase 2 — Module Development & PR Reviews
- [ ] **Lead:** `R/storage.R` & `main.R` completed and reviewed by QA.
- [ ] **Dev 1:** `R/crud.R` completed, reviewed by QA, merged by Lead.
- [ ] **Dev 2:** `R/validation.R` & `R/search_filter.R` completed, reviewed by QA, merged by Lead.
- [ ] **QA & Analyst:** `R/analytics_plots.R` completed, reviewed by Lead, merged by Lead.
- [ ] **GitHub Proof:** Branches (`main` + `LastNameFirst`) visible and **Merge Conflict resolution** screenshot captured.

### Phase 3 — End-to-End Testing & Required Screenshots (Uncropped, Showing System Clock/Date!)
- [ ] **Section 1:** Brief 3–4 sentence Project Overview + Screenshot of RStudio Files Pane (`.Rproj`, `.gitignore`, `main.R`, `R/`, `data/` with CSV, `plots/` with PNGs).
- [ ] **Section 2:** Complete R Source Code Listing in **Consolas 9 pt** (or legible full-editor screenshots) covering `main.R` + all 5 files in `R/`.
- [ ] **Section 3.1:** Console screenshot — Initial Empty Dataset (10-column `student_records` with **0 rows**).
- [ ] **Section 3.2:** Console screenshot — Create (adding **at least 8 student records** across **BSIT, BSCS, BSIS**).
- [ ] **Section 3.3:** Console screenshot — Read & Search/Filter (`dplyr::filter` by Program and Remarks).
- [ ] **Section 3.4:** Console screenshot — Update (modifying Midterm/Final grades + auto-recalculation of `FinalAverage` & `Remarks`).
- [ ] **Section 3.5:** Console screenshot — Delete record + CSV Persistence (`write.csv`/`read.csv`) + viewing the exported CSV file.
- [ ] **Section 3.6:** Console screenshot — Descriptive Statistical Summary Output (Mean, Median, SD, Min/Max `FinalAverage`, Pass Rate %).
- [ ] **Section 4.1:** High-res PNG Bar Chart (Passed vs. Failed by Program) + 2–3 sentence Analytical Interpretation.
- [ ] **Section 4.2:** High-res PNG Scatter Plot with Trendline (`AttendanceRate` vs. `FinalAverage`) + 2–3 sentence Analytical Interpretation.

### Phase 4 — Video & Final Submission
- [ ] 5–8 minute HD (720p+) video recorded with all 4 members presenting live in RStudio.
- [ ] Video uploaded (Google Drive / YouTube Unlisted / MS Stream) with **"Anyone with the link can view"** permission verified in an incognito window.
- [ ] Clickable video URL pasted on Cover Page and submission section + screenshot of group presenting attached.
- [ ] Contribution Matrix totals **100%** and all names/student numbers are filled in.
- [ ] Final file named properly: **`FinalProject_R_LastName_FirstName.docx`** (or `.pdf`).
