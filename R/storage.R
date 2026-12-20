# ==============================================================================
# Module: R/storage.R
# Owner : Project Lead
# Role  : 10-column empty schema initialization and CSV persistence (save/load)
# ==============================================================================

#' Initialize an empty 10-column student_records data.frame (0 rows)
#'
#' @return An empty data.frame with the agreed 10 columns and R data types.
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

#' Save student_records data.frame to a local CSV file
#'
#' @param df data.frame containing student records.
#' @param filepath Destination CSV path (default: "data/student_records.csv").
#' @return Invisible TRUE if saved successfully, FALSE otherwise.
save_to_csv <- function(df, filepath = "data/student_records.csv") {
  target_dir <- dirname(filepath)
  if (!dir.exists(target_dir)) {
    dir.create(target_dir, recursive = TRUE, showWarnings = FALSE)
  }

  tryCatch(
    {
      write.csv(df, file = filepath, row.names = FALSE)
      cat(sprintf(
        "\n[SUCCESS] Saved %d student record(s) to '%s'.\n",
        nrow(df), filepath
      ))
      invisible(TRUE)
    },
    error = function(e) {
      cat(sprintf("\n[ERROR] Failed to save CSV: %s\n", conditionMessage(e)))
      invisible(FALSE)
    }
  )
}

#' Load student_records data.frame from a local CSV file with strict type casting
#'
#' @param filepath Source CSV path (default: "data/student_records.csv").
#' @return Loaded data.frame with proper column types, or NULL if load fails.
load_from_csv <- function(filepath = "data/student_records.csv") {
  if (!file.exists(filepath)) {
    cat(sprintf("\n[NOTICE] CSV file not found at '%s'.\n", filepath))
    return(NULL)
  }

  expected_cols <- names(init_student_records())

  tryCatch(
    {
      loaded <- read.csv(filepath, stringsAsFactors = FALSE)

      missing_cols <- setdiff(expected_cols, names(loaded))
      if (length(missing_cols) > 0) {
        cat(sprintf(
          "\n[ERROR] CSV is missing required column(s): %s\n",
          paste(missing_cols, collapse = ", ")
        ))
        return(NULL)
      }

      # Handle empty CSV (header only) safely before type casting
      if (nrow(loaded) == 0) {
        cat(sprintf("\n[NOTICE] CSV at '%s' has 0 student records. Returning empty roster.\n", filepath))
        return(init_student_records())
      }

      # Reorder to exact schema and cast every column to its expected R type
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

      if (any(is.na(loaded$StudentId)) || any(is.na(loaded$DateRecorded))) {
        cat("\n[WARNING] Some rows in the CSV have invalid StudentId or DateRecorded values (converted to NA).\n")
      }

      cat(sprintf(
        "\n[SUCCESS] Loaded %d student record(s) from '%s'.\n",
        nrow(loaded), filepath
      ))
      return(loaded)
    },
    error = function(e) {
      cat(sprintf("\n[ERROR] Failed to load CSV: %s\n", conditionMessage(e)))
      return(NULL)
    }
  )
}

#' Internal Y/N confirmation helper (uses get_yes_no() if loaded)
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

#' Interactive CSV Persistence Sub-Menu
#'
#' @param df Current student_records data.frame.
#' @param filepath CSV file path (default: "data/student_records.csv").
#' @return Updated data.frame if loaded from CSV, otherwise unchanged df.
handle_csv_menu <- function(df, filepath = "data/student_records.csv") {
  repeat {
    cat("\n--- Roster Export / Import (CSV) ---\n")
    if (file.exists(filepath)) {
      last_mod <- format(file.info(filepath)$mtime, "%Y-%m-%d %H:%M")
      cat(sprintf("  CSV Status: Found '%s' (Last saved: %s)\n", filepath, last_mod))
    } else {
      cat(sprintf("  CSV Status: No saved file at '%s' yet.\n", filepath))
    }
    cat(sprintf("  In Memory : %d student record(s)\n", nrow(df)))
    cat("------------------------------------\n")
    cat(sprintf("[1] Export Student Roster to CSV (%s)\n", filepath))
    cat(sprintf("[2] Import Student Roster from CSV (%s)\n", filepath))
    cat("[0] Return to Main Menu\n")

    choice <- trimws(readline(prompt = "Enter your selection (0-2): "))

    if (choice == "1") {
      if (nrow(df) == 0 && file.exists(filepath)) {
        warn_msg <- sprintf(
          "Roster in memory has 0 rows and '%s' already exists. Overwrite it? (Y/N): ",
          filepath
        )
        if (!confirm_csv_action(warn_msg)) {
          cat("\n[NOTICE] Export cancelled.\n")
          next
        }
      }
      if (isTRUE(save_to_csv(df, filepath))) {
        attr(df, "csv_synced") <- TRUE
      }
    } else if (choice == "2") {
      if (!file.exists(filepath)) {
        cat(sprintf("\n[NOTICE] CSV file not found at '%s'.\n", filepath))
        next
      }
      if (nrow(df) > 0) {
        warn_msg <- sprintf(
          "Importing will replace the %d student record(s) currently in memory. Continue? (Y/N): ",
          nrow(df)
        )
        if (!confirm_csv_action(warn_msg)) {
          cat("\n[NOTICE] Import cancelled.\n")
          next
        }
      }
      loaded <- load_from_csv(filepath)
      if (!is.null(loaded)) {
        df <- loaded
        attr(df, "csv_synced") <- TRUE
      }
    } else if (choice == "0") {
      break
    } else {
      cat("\n[ERROR] Invalid choice. Please enter 0, 1, or 2.\n")
    }
  }

  return(df)
}
