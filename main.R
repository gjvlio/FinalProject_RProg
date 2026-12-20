# ==============================================================================
# File  : main.R
# Owner : Project Lead
# Role  : Entry point, package/module loader, and interactive switch() menu loop
# ==============================================================================

# 1. Load Required Packages ----------------------------------------------------
required_packages <- c("dplyr", "ggplot2")
missing_packages  <- required_packages[!(required_packages %in% rownames(installed.packages()))]

if (length(missing_packages) > 0) {
  stop(sprintf(
    "Missing required package(s): %s. Install them with: install.packages(c(%s))",
    paste(missing_packages, collapse = ", "),
    paste(sprintf('"%s"', missing_packages), collapse = ", ")
  ))
}

suppressPackageStartupMessages({
  library(dplyr)
  library(ggplot2)
})

# 2. Source All Project Modules (validation.R before crud.R) -------------------
source("R/storage.R")
source("R/validation.R")
source("R/crud.R")
source("R/search_filter.R")
source("R/analytics_plots.R")

# 3. Main Menu Controller ------------------------------------------------------
display_main_menu <- function(record_count, has_unsaved = FALSE) {
  today_str <- format(Sys.Date(), "%B %d, %Y")
  status_str <- if (has_unsaved) {
    "Unsaved changes"
  } else if (record_count == 0) {
    "Fresh session"
  } else {
    "Synced"
  }

  cat("\n============================================================\n")
  cat("     RADAR — R-based Academic Data & Analytics Registry\n")
  cat("       Faculty & Academic Advising Console (All Programs)\n")
  cat("------------------------------------------------------------\n")
  cat(sprintf("  Date: %-22s | Enrolled Students: %d\n", today_str, record_count))
  cat(sprintf("  Roster Status: %s\n", status_str))
  cat("============================================================\n")
  cat("  STUDENT RECORDS\n")
  cat("    [1] Enroll / Add New Student\n")
  cat("    [2] View Class Roster (All Students)\n")
  cat("    [3] Search & Filter by Program or Standing\n")
  cat("    [4] Update Student Grades\n")
  cat("    [5] Remove Student Record\n")
  cat("\n  DATA MANAGEMENT\n")
  cat("    [6] Export / Import Roster (CSV)\n")
  cat("\n  ANALYTICS & REPORTS\n")
  cat("    [7] View Academic Performance Summary\n")
  cat("    [8] Generate Performance Charts\n")
  cat("\n  SESSION\n")
  cat("    [0] Exit RADAR\n")
  cat("============================================================\n")
}

pause_for_menu <- function() {
  invisible(readline(prompt = "\nPress [Enter] to return to the Main Menu..."))
}

run_app <- function() {
  # Always initialize empty 10-column data.frame (0 pre-defined rows)
  student_records <- init_student_records()

  cat("\n============================================================\n")
  cat("  Welcome to RADAR! Starting a fresh academic session.\n")
  cat(sprintf(
    "  Roster initialized: %d student(s) | %d tracked fields\n",
    nrow(student_records), ncol(student_records)
  ))
  cat("============================================================\n")
  str(student_records)

  # Optional rubric-safe startup prompt if a saved CSV already exists on disk
  default_csv <- "data/student_records.csv"
  if (file.exists(default_csv)) {
    cat(sprintf("\n[INFO] Existing roster found at '%s'.\n", default_csv))
    if (get_yes_no("Load existing roster now? (Y/N): ")) {
      loaded <- load_from_csv(default_csv)
      if (!is.null(loaded)) {
        student_records <- loaded
      }
    }
  } else {
    cat("\n[INFO] No saved CSV found yet. Select [1] to enroll new students.\n")
  }

  # Track whether in-memory records have unsaved edits
  has_unsaved <- FALSE

  repeat {
    display_main_menu(nrow(student_records), has_unsaved)
    choice <- trimws(readline(prompt = "Enter your selection (0-8): "))

    if (choice == "0") {
      if (has_unsaved && nrow(student_records) > 0) {
        if (get_yes_no("You have unsaved changes. Export to CSV before exiting? (Y/N): ")) {
          save_to_csv(student_records)
        }
      }
      cat("\nThank you for using RADAR (R-based Academic Data & Analytics Registry). Goodbye!\n")
      break
    }

    # Catch unexpected runtime errors (e.g., unimplemented module) without crashing the menu
    tryCatch(
      {
        switch(
          choice,
          "1" = {
            before_n <- nrow(student_records)
            student_records <- add_student(student_records)
            if (nrow(student_records) != before_n) has_unsaved <- TRUE
          },
          "2" = { view_all_students(student_records) },
          "3" = { search_filter_students(student_records) },
          "4" = {
            before_df <- student_records
            student_records <- update_student_grades(student_records)
            if (!identical(before_df, student_records)) has_unsaved <- TRUE
          },
          "5" = {
            before_n <- nrow(student_records)
            student_records <- delete_student(student_records)
            if (nrow(student_records) != before_n) has_unsaved <- TRUE
          },
          "6" = {
            student_records <- handle_csv_menu(student_records)
            if (isTRUE(attr(student_records, "csv_synced"))) {
              has_unsaved <- FALSE
              attr(student_records, "csv_synced") <- NULL
            }
          },
          "7" = { show_summary_stats(student_records) },
          "8" = { generate_plots(student_records) },
          {
            cat("\n[ERROR] Invalid selection. Please choose an option from 0 to 8.\n")
          }
        )
      },
      error = function(e) {
        cat(sprintf("\n[ERROR] Could not complete option [%s]: %s\n", choice, conditionMessage(e)))
      }
    )

    # Pause after direct actions so output stays visible before redrawing the menu
    if (choice %in% c("1", "2", "4", "5", "7", "8")) {
      pause_for_menu()
    }
  }

  invisible(student_records)
}

# Launch automatically when sourced in an interactive R/RStudio session
if (interactive()) {
  run_app()
}
