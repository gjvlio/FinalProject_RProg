# ==============================================================================
# Module: R/search_filter.R
# Owner : Developer 2
# Role  : Search and filter student_records using dplyr::filter()
# ==============================================================================

#' Prompt the user until a valid academic Remark ("Passed" or "Failed") is entered
#'
#' @param prompt Character prompt displayed to the user.
#' @return Normalized character scalar: "Passed" or "Failed".
get_valid_remarks <- function(prompt) {
  repeat {
    raw <- tolower(trimws(readline(prompt = prompt)))
    if (raw %in% c("back", "0")) {
      return(NULL)
    }
    if (raw == "passed") {
      return("Passed")
    } else if (raw == "failed") {
      return("Failed")
    }
    cat("[ERROR] Invalid remarks value. Please enter 'Passed', 'Failed', or 'back' to cancel.\n")
  }
}

#' Display filtered student records or a notice if none match
#'
#' @param results data.frame containing matched rows.
#' @param filter_label Character label describing the applied filter.
#' @return Invisible NULL.
display_filtered_results <- function(results, filter_label) {
  cat(sprintf("\n--- Filter Results: %s ---\n", filter_label))

  if (nrow(results) == 0) {
    cat("No matching records found.\n")
    return(invisible(NULL))
  }

  rownames(results) <- NULL
  print(results, row.names = FALSE)
  cat(sprintf("\nTotal matching record(s): %d\n", nrow(results)))
  if (interactive()) tryCatch(View(results, paste("Filter:", filter_label)), error = function(e) NULL)
  invisible(NULL)
}

#' Interactive Search & Filter Sub-Menu powered by dplyr::filter()
#'
#' @param df Current student_records data.frame.
#' @return Invisible NULL (read-only; does not modify student_records).
search_filter_students <- function(df) {
  if (is.null(df) || nrow(df) == 0) {
    cat("\n[NOTICE] No student records found. Add or load records before searching.\n")
    return(invisible(NULL))
  }

  program_list <- paste(VALID_PROGRAMS, collapse = ", ")

  repeat {
    cat("\n--- Search & Filter Student Records ---\n")
    cat(sprintf("[1] Filter by Program (%s)\n", program_list))
    cat("[2] Filter by Remarks (Passed / Failed)\n")
    cat("[3] Combined Filter (Program AND Remarks)\n")
    cat("[4] Search by Student ID or Name\n")
    cat("[0] Return to Main Menu\n")

    choice <- trimws(readline(prompt = "Enter your selection (0-4): "))

    if (choice == "1") {
      cat(sprintf("Available Programs: %s\n", program_list))
      target_program <- get_valid_program("Enter Program (or 'back' to cancel): ")
      if (is.null(target_program)) next
      results <- dplyr::filter(df, Program == target_program)
      display_filtered_results(results, sprintf("Program = %s", target_program))
    } else if (choice == "2") {
      target_remarks <- get_valid_remarks("Enter Remarks (Passed / Failed, or 'back'): ")
      if (is.null(target_remarks)) next
      results <- dplyr::filter(df, Remarks == target_remarks)
      display_filtered_results(results, sprintf("Remarks = %s", target_remarks))
    } else if (choice == "3") {
      cat(sprintf("Available Programs: %s\n", program_list))
      target_program <- get_valid_program("Enter Program (or 'back' to cancel): ")
      if (is.null(target_program)) next
      target_remarks <- get_valid_remarks("Enter Remarks (Passed / Failed, or 'back'): ")
      if (is.null(target_remarks)) next
      results <- dplyr::filter(
        df,
        Program == target_program & Remarks == target_remarks
      )
      display_filtered_results(
        results,
        sprintf("Program = %s AND Remarks = %s", target_program, target_remarks)
      )
    } else if (choice == "4") {
      query <- get_non_empty_string("Enter Student ID (full/partial) or Name keyword (or 'back'): ")
      if (is.null(query)) next
      if (grepl("^[0-9]+$", query)) {
        results <- dplyr::filter(df, grepl(query, as.character(StudentId), fixed = TRUE))
        display_filtered_results(results, sprintf("StudentId contains '%s'", query))
      } else {
        query_lower <- tolower(query)
        results <- dplyr::filter(df, grepl(query_lower, tolower(FullName), fixed = TRUE))
        display_filtered_results(results, sprintf("Name contains '%s'", query))
      }
    } else if (choice == "0") {
      break
    } else {
      cat("\n[ERROR] Invalid choice. Please enter a number from 0 to 4.\n")
    }
  }

  invisible(NULL)
}
