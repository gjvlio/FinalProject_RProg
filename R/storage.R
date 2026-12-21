# ==============================================================================
# Module: R/storage.R
# Owner : Project Lead
# Role  : 10-column empty schema and dynamic CSV Save / Save As / Import
# ==============================================================================

# 1. Empty 10-Column Schema ----------------------------------------------------
init_student_records <- function() {
  data.frame(
    StudentId      = integer(),
    FullName       = character(),
    Program        = character(),
    YearLevel      = integer(),
    MidtermGrade   = numeric(),
    FinalExamGrade = numeric(),
    AttendanceRate = numeric(),
    FinalAverage   = numeric(),
    Remarks        = character(),
    DateRecorded   = as.Date(character()),
    stringsAsFactors = FALSE
  )
}

# 2. Core CSV Save & Load ------------------------------------------------------
save_to_csv <- function(df, filepath = "data/student_records.csv") {
  target_dir <- dirname(filepath)
  if (!dir.exists(target_dir)) {
    dir.create(target_dir, recursive = TRUE, showWarnings = FALSE)
  }

  tryCatch(
    {
      write.csv(df, file = filepath, row.names = FALSE)
      cat("\n[SUCCESS] Saved", nrow(df), "student record(s) to", filepath, "\n")
      invisible(TRUE)
    },
    error = function(e) {
      cat("\n[ERROR] Failed to save CSV:", conditionMessage(e), "\n")
      invisible(FALSE)
    }
  )
}

load_from_csv <- function(filepath = "data/student_records.csv") {
  if (!file.exists(filepath)) {
    cat("\n[NOTICE] CSV file not found at", filepath, "\n")
    return(NULL)
  }

  expected_cols <- names(init_student_records())

  tryCatch(
    {
      loaded <- read.csv(filepath, stringsAsFactors = FALSE)

      missing_cols <- setdiff(expected_cols, names(loaded))
      if (length(missing_cols) > 0) {
        cat("\n[ERROR] CSV is missing required column(s):",
            paste(missing_cols, collapse = ", "), "\n")
        return(NULL)
      }

      if (nrow(loaded) == 0) {
        cat("\n[NOTICE] CSV has 0 records. Returning empty roster.\n")
        return(init_student_records())
      }

      # Keep exact column order and restore data types
      loaded <- loaded[, expected_cols, drop = FALSE]
      loaded$StudentId      <- suppressWarnings(as.integer(loaded$StudentId))
      loaded$FullName       <- as.character(loaded$FullName)
      loaded$Program        <- as.character(loaded$Program)
      loaded$YearLevel      <- suppressWarnings(as.integer(loaded$YearLevel))
      loaded$MidtermGrade   <- suppressWarnings(as.numeric(loaded$MidtermGrade))
      loaded$FinalExamGrade <- suppressWarnings(as.numeric(loaded$FinalExamGrade))
      loaded$AttendanceRate <- suppressWarnings(as.numeric(loaded$AttendanceRate))
      loaded$FinalAverage   <- suppressWarnings(as.numeric(loaded$FinalAverage))
      loaded$Remarks        <- as.character(loaded$Remarks)
      loaded$DateRecorded   <- as.Date(loaded$DateRecorded)
      rownames(loaded)      <- NULL

      # Strict data integrity checks (reject dirty/incomplete CSVs)
      has_na <- !complete.cases(loaded)
      has_blank <- !nzchar(trimws(loaded$FullName)) |
                   !nzchar(trimws(loaded$Program)) |
                   !nzchar(trimws(loaded$Remarks))
      bad_range <- loaded$YearLevel < 1 | loaded$YearLevel > 4 |
                   loaded$MidtermGrade < 0 | loaded$MidtermGrade > 100 |
                   loaded$FinalExamGrade < 0 | loaded$FinalExamGrade > 100 |
                   loaded$AttendanceRate < 0 | loaded$AttendanceRate > 100 |
                   loaded$FinalAverage < 0 | loaded$FinalAverage > 100
      bad_range[is.na(bad_range)] <- TRUE
      dup_id <- duplicated(loaded$StudentId)

      invalid_rows <- which(has_na | has_blank | bad_range | dup_id)
      if (length(invalid_rows) > 0) {
        cat("\n[ERROR] Import cancelled. CSV contains", length(invalid_rows),
            "invalid/incomplete row(s) (row:", paste(invalid_rows, collapse = ", "), ").\n")
        cat("        Check for missing values, duplicate StudentIds, or out-of-range grades/year.\n")
        return(NULL)
      }

      cat("\n[SUCCESS] Loaded", nrow(loaded), "student record(s) from", filepath, "\n")
      return(loaded)
    },
    error = function(e) {
      cat("\n[ERROR] Failed to load CSV:", conditionMessage(e), "\n")
      return(NULL)
    }
  )
}

# 3. Dynamic File Picker & Save / Save As Helpers ------------------------------
confirm_csv_action <- function(prompt) {
  if (exists("get_yes_no", mode = "function")) {
    return(get_yes_no(prompt))
  }
  repeat {
    ans <- tolower(trimws(readline(prompt = prompt)))
    if (ans %in% c("y", "yes")) return(TRUE)
    if (ans %in% c("n", "no"))  return(FALSE)
    cat("[ERROR] Please enter Y or N.\n")
  }
}

list_available_csvs <- function(data_dir = "data") {
  if (!dir.exists(data_dir)) return(character())
  files <- list.files(data_dir, pattern = "\\.csv$", ignore.case = TRUE)
  sort(files)
}

choose_csv_file <- function(data_dir = "data") {
  files <- list_available_csvs(data_dir)
  if (length(files) == 0) {
    cat("\n[NOTICE] No CSV files found in 'data/'.\n")
    return(NULL)
  }

  cat("\nAvailable CSV files in 'data/':\n")
  for (i in seq_along(files)) {
    cat(paste0("  [", i, "] ", files[i], "\n"))
  }
  cat("  [0] Cancel\n")

  repeat {
    raw <- trimws(readline(prompt = paste0("Select a file (0-", length(files), "): ")))
    if (tolower(raw) %in% c("0", "back")) {
      cat("\n[NOTICE] Import cancelled.\n")
      return(NULL)
    }
    if (grepl("^[0-9]+$", raw)) {
      idx <- suppressWarnings(as.integer(raw))
      if (!is.na(idx) && idx >= 1 && idx <= length(files)) {
        return(file.path(data_dir, files[idx]))
      }
    }
    cat("[ERROR] Invalid selection. Please enter a valid number.\n")
  }
}

prompt_save_roster <- function(df, active_file = NULL, data_dir = "data") {
  default_path <- file.path(data_dir, "student_records.csv")

  repeat {
    if (is.null(active_file)) {
      cat("\n--- Save Roster (New Session) ---\n")
      cat("  [1] Save as default (", default_path, ")\n", sep = "")
      cat("  [2] Save As (new filename in data/)\n")
      cat("  [0] Cancel\n")
    } else {
      cat("\n--- Save Roster (Active File:", basename(active_file), ") ---\n")
      cat("  [1] Save (update ", active_file, ")\n", sep = "")
      cat("  [2] Save As (new copy in data/)\n")
      cat("  [0] Cancel\n")
    }

    sub_choice <- trimws(readline(prompt = "Select save option (0-2): "))
    if (tolower(sub_choice) %in% c("0", "back")) {
      cat("\n[NOTICE] Export cancelled.\n")
      return(NULL)
    }

    if (sub_choice == "1") {
      target_path <- if (is.null(active_file)) default_path else active_file
    } else if (sub_choice == "2") {
      fname <- trimws(readline(prompt = "Enter new CSV filename (or '0' to cancel): "))
      if (tolower(fname) %in% c("0", "back") || !nzchar(fname)) {
        cat("\n[NOTICE] Save As cancelled.\n")
        next
      }
      fname <- basename(fname)
      if (!endsWith(tolower(fname), ".csv")) {
        fname <- paste0(fname, ".csv")
      }
      target_path <- file.path(data_dir, fname)
    } else {
      cat("[ERROR] Invalid option. Please enter 0, 1, or 2.\n")
      next
    }

    # Confirm overwrite for 0-row exports, Save As collisions, or fresh-session default
    is_updating_active <- (sub_choice == "1" && !is.null(active_file))
    if (file.exists(target_path) && (!is_updating_active || nrow(df) == 0)) {
      msg <- paste0("'", target_path, "' already exists. Overwrite with ",
                    nrow(df), " record(s)? (Y/N): ")
      if (!confirm_csv_action(msg)) {
        cat("\n[NOTICE] Export cancelled.\n")
        return(NULL)
      }
    }

    if (isTRUE(save_to_csv(df, target_path))) return(target_path)
    return(NULL)
  }
}

# 4. CSV Persistence Sub-Menu --------------------------------------------------
handle_csv_menu <- function(df, active_file = NULL, data_dir = "data") {
  synced <- FALSE

  repeat {
    csv_files    <- list_available_csvs(data_dir)
    active_label <- if (is.null(active_file)) "(New Session)" else basename(active_file)

    cat("\n--- Roster Export / Import (CSV) ---\n")
    cat("  Active File:", active_label, "| In Memory:", nrow(df), "record(s)\n")
    cat("  CSV Files in 'data/':", length(csv_files), "file(s)\n")
    cat("------------------------------------\n")
    cat("[1] Save / Export Roster (Save or Save As)\n")
    cat("[2] Import Student Roster from CSV (Choose File)\n")
    cat("[0] Return to Main Menu\n")

    choice <- trimws(readline(prompt = "Enter your selection (0-2): "))

    if (choice == "1") {
      saved_path <- prompt_save_roster(df, active_file = active_file, data_dir = data_dir)
      if (!is.null(saved_path)) {
        active_file <- saved_path
        synced      <- TRUE
      }
    } else if (choice == "2") {
      filepath <- choose_csv_file(data_dir)
      if (is.null(filepath)) next

      if (nrow(df) > 0) {
        msg <- paste0("Importing '", basename(filepath), "' will replace the ",
                      nrow(df), " record(s) in memory. Continue? (Y/N): ")
        if (!confirm_csv_action(msg)) {
          cat("\n[NOTICE] Import cancelled.\n")
          next
        }
      }
      loaded <- load_from_csv(filepath)
      if (!is.null(loaded)) {
        df          <- loaded
        active_file <- filepath
        synced      <- TRUE
      }
    } else if (choice == "0") {
      break
    } else {
      cat("\n[ERROR] Invalid choice. Please enter 0, 1, or 2.\n")
    }
  }

  return(list(df = df, active_file = active_file, synced = synced))
}
