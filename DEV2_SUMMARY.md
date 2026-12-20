# Developer 2 — Handover & Module Guide (`R/validation.R` & `R/search_filter.R`)

> **Branch:** `CabralShikina` (local — not yet pushed due to GitHub 403 permission error)  
> **Scope:** Developer 2 (Member 3) — Wave 1 & Wave 2  
> **Updated:** 2026-12-20  
> **Status:** All Dev 2 coding tasks and tests are complete. Ready for push, PR, and QA review.

---

## 1. Commits on Branch `CabralShikina`

No other team members' files (`main.R`, `R/storage.R`, `R/crud.R`, `R/analytics_plots.R`) were modified.

| Commit | Files | Description |
| :--- | :--- | :--- |
| `76ac6ab` | `R/validation.R` | Wave 1: Input validation helpers, auto-ID generator, grade/remarks computation |
| `0f4754c` | `R/search_filter.R` | Wave 2: Read-only `dplyr::filter()` search & filter sub-menu |
| `3df5357` | `R/validation.R`, `R/search_filter.R` | Expanded `VALID_PROGRAMS` to all 9 programs with canonical case matching (`BSCpE`) and dynamic prompts |

### Mock Database Integration
- **Integrated `student_records_mock.csv` as `data/student_records.csv`** (100 rows, 10 exact columns matching `init_student_records()`), ready to load directly via menu option `[6]` → `[2]` (`load_from_csv()`).
- The original `student_records_mock.csv` in the project root was kept intact as a backup.
- `VALID_PROGRAMS` covers all 8 programs in `data/student_records.csv` (`BSA`, `BSBA-FM`, `BSBA-MM`, `BSCS`, `BSCpE`, `BSED-MATH`, `BSIT`, `BSPSY`) plus `BSIS` (0 rows, kept from `PROJECT_BRIEF.md`).

### Untracked Local Files (Not Committed)
- `data/student_records.csv` — integrated copy of `student_records_mock.csv` (100 rows, 10 exact columns) for runtime testing via menu `[6]` → `[2]`
- `student_records_mock.csv` — original mock dataset backup

---

## 2. Public API & Integration Reference (For Dev 1 & Team)

Source `R/validation.R` **before** `R/crud.R` and `R/search_filter.R` (already done in `main.R` lines 25–29).

### Constants (`R/validation.R`)
```r
VALID_PROGRAMS <- c(
  "BSIT", "BSCS", "BSIS",
  "BSA", "BSBA-FM", "BSBA-MM",
  "BSCpE", "BSED-MATH", "BSPSY"
)
```
> **Important:** `BSCpE` uses mixed case to match the values in `data/student_records.csv`. Always obtain program codes via `get_valid_program()` so casing stays canonical.

### Input Validators (`R/validation.R`)

| Function | Behavior | Return Type |
| :--- | :--- | :--- |
| `get_non_empty_string(prompt)` | Trims whitespace and re-prompts on blank input. | `character(1)` |
| `get_valid_program(prompt, valid_programs = VALID_PROGRAMS)` | Matches **case-insensitively** and returns the **canonical** code (e.g., `"bscpe"` → `"BSCpE"`). Re-prompts on invalid values. | `character(1)` |
| `get_valid_integer(prompt, min_val = -Inf, max_val = Inf)` | Rejects blanks, text, decimals, scientific notation, non-finite values, overflow, and out-of-range values. | `integer(1)` |
| `get_valid_numeric(prompt, min_val = -Inf, max_val = Inf)` | Rejects blanks, text, `Inf`/`NaN`/`NA`, scientific notation, trailing dots, and out-of-range values. | `numeric(1)` |

### Auto-ID & Computed Field Helpers (`R/validation.R`)

| Function | Formula / Behavior | Return Type |
| :--- | :--- | :--- |
| `generate_next_id(df)` | Returns `2026001L` if `df` is `NULL`, 0 rows, or all `NA`; else `as.integer(max(df$StudentId, na.rm = TRUE) + 1L)`. | `integer(1)` |
| `compute_final_average(midterm, final_exam)` | `round((midterm * 0.40) + (final_exam * 0.60), 2)` *(works on scalars and vectors)* | `numeric` |
| `compute_remarks(final_avg)` | `ifelse(final_avg >= 75.00, "Passed", "Failed")` *(works on scalars and vectors)* | `character` |

### Search & Filter (`R/search_filter.R`)

| Function | Behavior | Return Value |
| :--- | :--- | :--- |
| `search_filter_students(df)` | Read-only interactive menu powered by explicit `dplyr::filter()`. Handles `NULL` / 0-row datasets cleanly. Does not mutate `student_records`. | `invisible(NULL)` |

Menu options inside `search_filter_students(df)`:
- **`[1]` Filter by Program** — uses `get_valid_program()` and `dplyr::filter(df, Program == target_program)`.
- **`[2]` Filter by Remarks** — accepts `Passed`/`Failed` (case-insensitive) and filters via `dplyr::filter(df, Remarks == target_remarks)`.
- **`[3]` Combined Filter** — `Program` AND `Remarks`. *(Optional bonus from brief)*
- **`[4]` Search by Student ID or Name** — exact `StudentId` lookup (with overflow guard) or case-insensitive substring match using `fixed = TRUE` (safe against characters like `(` or `.`). *(Optional bonus from brief)*
- **`[0]` Return to Main Menu**

---

## 3. Team-Member Action Guide

### For Project Lead (`main.R`, `R/storage.R`, GitHub)
1. **Grant push access** (or confirm collaborator invite) for **`CShikina`** on `gjvlio/FinalProject_RProg` so `CabralShikina` can be pushed.
2. **Align program labels:** `main.R` line 37 and `PROJECT_BRIEF.md` still say `BSIT/BSCS/BSIS`, while `student_records_mock.csv` (`data/student_records.csv`) actually has **8 programs** (`BSA`, `BSBA-FM`, `BSBA-MM`, `BSCS`, `BSCpE`, `BSED-MATH`, `BSIT`, `BSPSY` — and `0` rows of `BSIS`). Decide whether to update those display strings/docs to match the expanded 9-program `VALID_PROGRAMS`.
3. **Decide on mock CSV in Git:** Confirm whether `data/student_records.csv` should stay local/untracked (per `PROJECT_BRIEF.md`: generated at runtime) or be shared/committed for everyone's testing.
4. **PR merge:** Wait for QA approval on the `CabralShikina` PR before merging into `main`.

### For Developer 1 (`R/crud.R`)
You can immediately reuse Dev 2's helpers in `R/crud.R` — example pattern for `add_student(df)`:

```r
full_name  <- get_non_empty_string("Enter Full Name: ")
program    <- get_valid_program(sprintf("Enter Program (%s): ", paste(VALID_PROGRAMS, collapse = ", ")))
year_level <- get_valid_integer("Enter Year Level (1-4): ", 1, 4)
midterm    <- get_valid_numeric("Enter Midterm Grade (0-100): ", 0, 100)
final_exam <- get_valid_numeric("Enter Final Exam Grade (0-100): ", 0, 100)
attendance <- get_valid_numeric("Enter Attendance Rate (0-100): ", 0, 100)

next_id    <- generate_next_id(df)
final_avg  <- compute_final_average(midterm, final_exam)
remarks    <- compute_remarks(final_avg)
```

For **`update_student_grades(df)`** and **`delete_student(df)`**:
- You can reuse `get_valid_integer("Enter Student ID: ", 2026001)` (or pass explicit `min_val` / `max_val`) to validate numeric ID input cleanly before checking `target_id %in% df$StudentId`.
- Reuse `get_valid_numeric(..., 0, 100)`, `compute_final_average()`, and `compute_remarks()` on updates.
- Remember to **`return(df)`** from `add_student()`, `update_student_grades()`, and `delete_student()`.

### For QA & Data Analyst (`R/analytics_plots.R` + Reviews & Testing)
1. **Chart layout note:** Because `data/student_records.csv` contains **8 programs** (not just 3), consider rotating x-axis labels (e.g., `theme(axis.text.x = element_text(angle = 30, hjust = 1))`) or using `coord_flip()` in the bar chart (`plots/pass_fail_by_program.png`) so labels (`BSED-MATH`, `BSBA-FM`, `BSBA-MM`) don't overlap.
2. **Dataset distribution check (`data/student_records.csv` — 100 rows):**
   - `BSA`: 13 | `BSCpE`: 13 | `BSCS`: 13 | `BSIT`: 13
   - `BSBA-FM`: 12 | `BSBA-MM`: 12 | `BSED-MATH`: 12 | `BSPSY`: 12
   - `BSIS`: 0 *(valid code, expect 0 rows when filtering)*
3. **Suggested PR Review Checks for `CabralShikina`:**
   - Blank/text/decimal/out-of-range inputs are rejected without crashing.
   - `"bscpe"` normalizes to `"BSCpE"` and matches all 13 `BSCpE` records.
   - Filtering `"BSIS"` prints `No matching records found.` without error.
   - `search_filter_students()` leaves `student_records` unmodified and handles empty 0-row datasets.
   - `generate_next_id()` returns `2026001L` on empty `df` and `2026101L` after loading `data/student_records.csv`.

---

## 4. Verification Already Run (R 4.5.2)

- **Packages:** `dplyr: TRUE`, `ggplot2: FALSE` *(install `ggplot2` before running `main.R` end-to-end)*.
- **Automated unit & integration tests passed with zero warnings/errors:**
  - Clean sourcing of `R/storage.R`, `R/validation.R`, and `R/search_filter.R` (no stray output).
  - `generate_next_id()`, `compute_final_average()`, and `compute_remarks()` boundary (`74.99` vs `75.00`, `0`, `100`), rounding, and vectorized checks.
  - Mocked `readline()` checks for all 4 validators (blanks, text, decimals, `Inf`/`NaN`/`NA`, overflow, out-of-range).
  - `search_filter_students()` across empty `df`, invalid menu choices, all 4 filter/search options, overflow IDs, partial names, and regex characters (`(jr.)`).
  - CSV round-trip compatibility with `R/storage.R`.
  - Real `data/student_records.csv` test: 100 rows loaded, all 8 CSV programs present in `VALID_PROGRAMS`, `"bscpe"` → `"BSCpE"` (13 rows), `"bsed-math"` (12 rows), `"bsis"` (0 rows notice).

### Quick Standalone Test (No `ggplot2` Needed)
```r
source("R/storage.R")
source("R/validation.R")
source("R/search_filter.R")

df <- load_from_csv()        # Loads 100 rows from data/student_records.csv
generate_next_id(df)         # Should return 2026101L
search_filter_students(df)   # Try Program = bscpe, Remarks = failed, or Name = dela
```

---

## 5. Remaining Dev 2 Steps

- [ ] Get push access for `CShikina` on `gjvlio/FinalProject_RProg` (currently blocked by HTTP 403).
- [ ] Run `git push -u origin CabralShikina`.
- [ ] Open a PR from `CabralShikina` into `main` on GitHub and address QA review feedback.
- [ ] Coordinate the required Merge Conflict resolution screenshot if assigned to Dev 2.
- [ ] Run `install.packages("ggplot2")` locally to run `main.R` end-to-end.
- [ ] Present the `3:15–4:45` live demo segment (`R/validation.R` + `R/search_filter.R`) in RStudio.
