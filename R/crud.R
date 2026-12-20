# ==============================================================================
# Module: R/crud.R
# Owner : Developer 1
# Role  : Full CRUD operations (Create, Read, Update Grades, Delete)
# ==============================================================================

# 1. Internal Helpers ----------------------------------------------------------

#' Prompt for a Yes/No confirmation
get_yes_no <- function(prompt) {
  repeat {
    ans <- tolower(trimws(readline(prompt = prompt)))
    if (ans %in% c("y", "yes")) return(TRUE)
    if (ans %in% c("n", "no"))  return(FALSE)
    cat("[ERROR] Please enter Y or N.\n")
  }
}

#' Look up a student's row index by StudentId (returns NULL if cancelled)
find_student_index <- function(df, action_label) {
  prompt_msg <- sprintf("Enter Student ID to %s (or 0 to cancel): ", action_label)

  repeat {
    target_id <- get_valid_integer(prompt_msg, min_val = 0L)
    if (is.null(target_id) || target_id == 0L) {
      cat("\n[NOTICE] Action cancelled.\n")
      return(NULL)
    }

    idx <- which(df$StudentId == target_id)
    if (length(idx) > 0) return(idx[1])

    cat(sprintf("[ERROR] Student ID %d not found. Try again or enter 0 to cancel.\n", target_id))
  }
}

# 2. CRUD Operations -----------------------------------------------------------

#' Add a new student record to student_records
add_student <- function(df) {
  cat("\n--- Enroll / Add New Student (type 'back' at any prompt to cancel) ---\n")

  if (is.null(df)) df <- init_student_records()

  # Prompt for student name (0 or 'back' cancels) and warn if it already exists
  full_name <- get_non_empty_string("Enter Full Name (or '0'/'back' to cancel): ")
  if (is.null(full_name) || full_name == "0") {
    cat("\n[NOTICE] Enrollment cancelled.\n")
    return(df)
  }
  if (nrow(df) > 0 && any(tolower(trimws(df$FullName)) == tolower(full_name))) {
    cat(sprintf("[WARNING] '%s' is already in the roster.\n", full_name))
    if (!get_yes_no("Enroll anyway? (Y/N): ")) {
      cat("\n[NOTICE] Enrollment cancelled.\n")
      return(df)
    }
  }

  # Collect validated program, year level, grades, and attendance
  cat(sprintf("Available Programs: %s\n", paste(VALID_PROGRAMS, collapse = ", ")))
  program       <- get_valid_program("Enter Program: ")
  if (is.null(program)) { cat("\n[NOTICE] Enrollment cancelled.\n"); return(df) }

  year_level    <- get_valid_integer("Enter Year Level (1-4): ", min_val = 1L, max_val = 4L)
  if (is.null(year_level)) { cat("\n[NOTICE] Enrollment cancelled.\n"); return(df) }

  midterm_grade <- get_valid_numeric("Enter Midterm Grade (0-100): ", min_val = 0, max_val = 100)
  if (is.null(midterm_grade)) { cat("\n[NOTICE] Enrollment cancelled.\n"); return(df) }

  final_grade   <- get_valid_numeric("Enter Final Exam Grade (0-100): ", min_val = 0, max_val = 100)
  if (is.null(final_grade)) { cat("\n[NOTICE] Enrollment cancelled.\n"); return(df) }

  attendance    <- get_valid_numeric("Enter Attendance Rate (0-100): ", min_val = 0, max_val = 100)
  if (is.null(attendance)) { cat("\n[NOTICE] Enrollment cancelled.\n"); return(df) }

  # Compute auto-generated fields
  student_id    <- generate_next_id(df)
  final_average <- compute_final_average(midterm_grade, final_grade)
  remarks       <- compute_remarks(final_average)
  date_recorded <- Sys.Date()

  # Build a 1-row data.frame matching the 10-column schema
  new_row <- data.frame(
    StudentId      = as.integer(student_id),
    FullName       = as.character(full_name),
    Program        = as.character(program),
    YearLevel      = as.integer(year_level),
    MidtermGrade   = as.numeric(midterm_grade),
    FinalExamGrade = as.numeric(final_grade),
    AttendanceRate = as.numeric(attendance),
    FinalAverage   = as.numeric(final_average),
    Remarks        = as.character(remarks),
    DateRecorded   = as.Date(date_recorded),
    stringsAsFactors = FALSE
  )

  # Append the new student and reset row numbers
  df <- rbind(df, new_row)
  rownames(df) <- NULL

  # Print enrollment confirmation
  cat("\n[SUCCESS] Student enrolled!\n")
  cat(sprintf("  ID: %d | Name: %s | Program: %s (Year %d)\n",
              student_id, full_name, program, year_level))
  cat(sprintf("  Final Average: %.2f | Remarks: %s | Date: %s\n",
              final_average, remarks, format(date_recorded, "%Y-%m-%d")))

  return(df)
}

#' Display all student records in a clean table
view_all_students <- function(df) {
  cat("\n--- Class Roster (All Students) ---\n")

  # Handle empty roster
  if (is.null(df) || nrow(df) == 0) {
    cat("No student records found.\n")
    return(invisible(NULL))
  }

  # Print table without row numbers, followed by pass/fail totals
  rownames(df) <- NULL
  print(df, row.names = FALSE)

  passed_count <- sum(df$Remarks == "Passed", na.rm = TRUE)
  failed_count <- sum(df$Remarks == "Failed", na.rm = TRUE)
  cat(sprintf("\nTotal Student(s): %d | Passed: %d | Failed: %d\n",
              nrow(df), passed_count, failed_count))

  if (interactive()) tryCatch(View(df, "Student Records"), error = function(e) NULL)

  invisible(NULL)
}

#' Update a student's grades and recalculate FinalAverage & Remarks
update_student_grades <- function(df) {
  cat("\n--- Update Student Grades ---\n")

  # Guard against empty roster
  if (is.null(df) || nrow(df) == 0) {
    cat("\n[NOTICE] No student records found. Add or load records first.\n")
    return(df)
  }

  # Pop up spreadsheet viewer for StudentId reference
  if (interactive()) tryCatch(View(df, "Student Records"), error = function(e) NULL)

  # Find the target student row
  idx <- find_student_index(df, "update")
  if (is.null(idx)) return(df)

  # Show current student record and confirm identity
  cat(sprintf("\nSelected: [%d] %s (%s, Year %d)\n",
              df$StudentId[idx], df$FullName[idx], df$Program[idx], df$YearLevel[idx]))
  cat(sprintf("Current : Midterm = %.2f | Final Exam = %.2f | Attendance = %.1f%% | Avg = %.2f (%s)\n\n",
              df$MidtermGrade[idx], df$FinalExamGrade[idx], df$AttendanceRate[idx],
              df$FinalAverage[idx], df$Remarks[idx]))

  if (!get_yes_no("Is this the student you're referring to? (Y/N): ")) {
    cat("\n[NOTICE] Update cancelled.\n")
    return(df)
  }

  old_avg     <- df$FinalAverage[idx]
  old_remarks <- df$Remarks[idx]

  new_midterm    <- df$MidtermGrade[idx]
  new_final      <- df$FinalExamGrade[idx]
  new_attendance <- df$AttendanceRate[idx]
  changed        <- FALSE

  # Prompt Y/N for each field so unchanged grades don't need re-typing
  if (get_yes_no("Update Midterm Grade? (Y/N): ")) {
    val <- get_valid_numeric("Enter New Midterm Grade (0-100, or 'back'): ", min_val = 0, max_val = 100)
    if (is.null(val)) { cat("\n[NOTICE] Update cancelled.\n"); return(df) }
    new_midterm <- val
    changed <- TRUE
  }

  if (get_yes_no("Update Final Exam Grade? (Y/N): ")) {
    val <- get_valid_numeric("Enter New Final Exam Grade (0-100, or 'back'): ", min_val = 0, max_val = 100)
    if (is.null(val)) { cat("\n[NOTICE] Update cancelled.\n"); return(df) }
    new_final <- val
    changed <- TRUE
  }

  if (get_yes_no("Update Attendance Rate? (Y/N): ")) {
    val <- get_valid_numeric("Enter New Attendance Rate (0-100, or 'back'): ", min_val = 0, max_val = 100)
    if (is.null(val)) { cat("\n[NOTICE] Update cancelled.\n"); return(df) }
    new_attendance <- val
    changed <- TRUE
  }

  if (!changed) {
    cat("\n[NOTICE] No changes made.\n")
    return(df)
  }

  # Recalculate FinalAverage and Remarks, then save into df
  new_avg     <- compute_final_average(new_midterm, new_final)
  new_remarks <- compute_remarks(new_avg)

  df$MidtermGrade[idx]   <- as.numeric(new_midterm)
  df$FinalExamGrade[idx] <- as.numeric(new_final)
  df$AttendanceRate[idx] <- as.numeric(new_attendance)
  df$FinalAverage[idx]   <- as.numeric(new_avg)
  df$Remarks[idx]        <- as.character(new_remarks)

  # Print before/after summary
  cat("\n[SUCCESS] Student grades updated!\n")
  cat(sprintf("  Previous: Avg = %.2f (%s)\n", old_avg, old_remarks))
  cat(sprintf("  Updated : Midterm = %.2f | Final Exam = %.2f | Attendance = %.1f%% | Avg = %.2f (%s)\n",
              new_midterm, new_final, new_attendance, new_avg, new_remarks))

  return(df)
}

#' Delete a student record after confirmation
delete_student <- function(df) {
  cat("\n--- Remove Student Record ---\n")

  # Guard against empty roster
  if (is.null(df) || nrow(df) == 0) {
    cat("\n[NOTICE] No student records found. Add or load records first.\n")
    return(df)
  }

  # Pop up spreadsheet viewer for StudentId reference
  if (interactive()) tryCatch(View(df, "Student Records"), error = function(e) NULL)

  # Find the target student row
  idx <- find_student_index(df, "delete")
  if (is.null(idx)) return(df)

  target_id   <- df$StudentId[idx]
  target_name <- df$FullName[idx]

  # Show matched student and confirm deletion
  cat(sprintf("\nMatched: [%d] %s (%s, Year %d) | Final Avg: %.2f (%s)\n",
              target_id, target_name, df$Program[idx], df$YearLevel[idx],
              df$FinalAverage[idx], df$Remarks[idx]))

  if (!get_yes_no(sprintf("Are you sure you want to delete %s (ID: %d)? (Y/N): ", target_name, target_id))) {
    cat("\n[NOTICE] Deletion cancelled.\n")
    return(df)
  }

  # Remove row and reset row numbers
  df <- df[-idx, , drop = FALSE]
  rownames(df) <- NULL

  cat(sprintf("\n[SUCCESS] Deleted student record: %s (ID: %d).\n", target_name, target_id))
  return(df)
}
