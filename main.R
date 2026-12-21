# ==============================================================================
# File  : main.R
# Owner : Project Lead
# Role  : Entry point, package/module loader, and interactive switch() menu loop
# ==============================================================================

# 1. Load Required Packages ----------------------------------------------------
if (!require("dplyr", quietly = TRUE)) {
  install.packages("dplyr")
  library(dplyr)
}
if (!require("ggplot2", quietly = TRUE)) {
  install.packages("ggplot2")
  library(ggplot2)
}

# 2. Source All Project Modules (validation.R before crud.R) -------------------
source("R/storage.R")
source("R/validation.R")
source("R/crud.R")
source("R/search_filter.R")
source("R/analytics_plots.R")

# 3. Main Menu Controller ------------------------------------------------------
display_main_menu <- function(record_count, has_unsaved = FALSE, active_file = NULL) {
  today_str  <- format(Sys.Date(), "%B %d, %Y")
  file_str   <- if (is.null(active_file)) "(New Session)" else basename(active_file)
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
  cat("  Date  :", today_str, "| Recorded Students:", record_count, "\n")
  cat("  File  :", file_str, "| Status:", status_str, "\n")
  cat("============================================================\n")
  cat("  STUDENT RECORDS\n")
  cat("    [1] Add New Student Record\n")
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
  # Always initialize an empty 10-column data.frame (0 pre-defined rows)
  student_records <- init_student_records()

  cat("\n============================================================\n")
  cat("  Welcome to RADAR! Starting a fresh academic session.\n")
  cat("  Roster initialized:", nrow(student_records), "student(s) |",
      ncol(student_records), "tracked fields\n")
  cat("============================================================\n")
  str(student_records)
  cat("\n[INFO] Starting fresh at 0 rows. Use [1] to add a student record or [6] to import a CSV.\n")

  active_file <- NULL
  has_unsaved <- FALSE

  repeat {
    display_main_menu(nrow(student_records), has_unsaved, active_file)
    choice <- trimws(readline(prompt = "Enter your selection (0-8): "))

    if (choice == "0") {
      if (has_unsaved && nrow(student_records) > 0) {
        if (get_yes_no("You have unsaved changes. Save / Export to CSV before exiting? (Y/N): ")) {
          saved_path <- prompt_save_roster(student_records, active_file = active_file)
          if (!is.null(saved_path)) active_file <- saved_path
        }
      }
      cat("\nThank you for using RADAR (R-based Academic Data & Analytics Registry). Goodbye!\n")
      break
    }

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
            csv_res         <- handle_csv_menu(student_records, active_file = active_file)
            student_records <- csv_res$df
            active_file     <- csv_res$active_file
            if (isTRUE(csv_res$synced)) has_unsaved <- FALSE
          },
          "7" = { show_summary_stats(student_records) },
          "8" = { generate_plots(student_records) },
          {
            cat("\n[ERROR] Invalid selection. Please choose an option from 0 to 8.\n")
          }
        )
      },
      error = function(e) {
        cat("\n[ERROR] Could not complete option [", choice, "]: ",
            conditionMessage(e), "\n", sep = "")
      }
    )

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
