# ==============================================================================
# Module: R/validation.R
# Owner : Developer 2
# Role  : Shared input validation helpers, auto-ID generator, and grade helpers
# ==============================================================================

# Valid degree programs accepted across the system
# Note: BSCpE preserves canonical mixed case to match data/student_records.csv
VALID_PROGRAMS <- c(
  "BSIT", "BSCS", "BSIS",
  "BSA", "BSBA-FM", "BSBA-MM",
  "BSCpE", "BSED-MATH", "BSPSY"
)

# 1. Input Validation Helpers --------------------------------------------------

#' Prompt the user until a non-empty, trimmed string is entered
#'
#' @param prompt Character prompt displayed to the user.
#' @return A non-empty trimmed character string.
get_non_empty_string <- function(prompt) {
  repeat {
    val <- trimws(readline(prompt = prompt))
    if (tolower(val) == "back") {
      return(NULL)
    }
    if (nzchar(val)) {
      return(val)
    }
    cat("[ERROR] Input cannot be empty. Please enter a valid value (or 'back' to cancel).\n")
  }
}

#' Prompt the user until a valid degree program code is entered
#'
#' Matches input case-insensitively and returns the canonical program code.
#'
#' @param prompt Character prompt displayed to the user.
#' @param valid_programs Character vector of allowed program codes.
#' @return Validated canonical character program code.
get_valid_program <- function(prompt, valid_programs = VALID_PROGRAMS) {
  allowed_upper <- toupper(valid_programs)

  repeat {
    raw <- trimws(readline(prompt = prompt))
    if (tolower(raw) %in% c("back", "0")) {
      return(NULL)
    }
    idx <- match(toupper(raw), allowed_upper)
    if (!is.na(idx)) {
      return(valid_programs[idx])
    }
    cat(sprintf(
      "[ERROR] Invalid program '%s'. Allowed options: %s.\n",
      raw, paste(valid_programs, collapse = ", ")
    ))
  }
}

#' Prompt the user until a valid integer within [min_val, max_val] is entered
#'
#' Rejects empty input, text, decimals, non-finite values, and out-of-range values.
#'
#' @param prompt Character prompt displayed to the user.
#' @param min_val Minimum allowed integer value (inclusive).
#' @param max_val Maximum allowed integer value (inclusive).
#' @return Validated integer scalar.
get_valid_integer <- function(prompt, min_val = -Inf, max_val = Inf) {
  repeat {
    raw <- trimws(readline(prompt = prompt))

    if (tolower(raw) == "back") {
      return(NULL)
    }

    if (!nzchar(raw)) {
      cat("[ERROR] Input cannot be empty. Please enter a whole number.\n")
      next
    }

    if (!grepl("^[+-]?[0-9]+$", raw)) {
      cat("[ERROR] Invalid input. Please enter a whole number (no text or decimals).\n")
      next
    }

    num <- suppressWarnings(as.numeric(raw))
    if (is.na(num) || !is.finite(num)) {
      cat("[ERROR] Invalid number. Please try again.\n")
      next
    }

    if (num < min_val || num > max_val) {
      cat(sprintf(
        "[ERROR] Value must be between %s and %s.\n",
        format(min_val, scientific = FALSE),
        format(max_val, scientific = FALSE)
      ))
      next
    }

    if (abs(num) > .Machine$integer.max) {
      cat("[ERROR] Integer value exceeds the supported range.\n")
      next
    }

    return(as.integer(num))
  }
}

#' Prompt the user until a valid numeric value within [min_val, max_val] is entered
#'
#' Rejects empty input, text, non-finite values, and out-of-range values.
#'
#' @param prompt Character prompt displayed to the user.
#' @param min_val Minimum allowed numeric value (inclusive).
#' @param max_val Maximum allowed numeric value (inclusive).
#' @return Validated numeric scalar.
get_valid_numeric <- function(prompt, min_val = -Inf, max_val = Inf) {
  repeat {
    raw <- trimws(readline(prompt = prompt))

    if (tolower(raw) == "back") {
      return(NULL)
    }

    if (!nzchar(raw)) {
      cat("[ERROR] Input cannot be empty. Please enter a numeric value.\n")
      next
    }

    if (!grepl("^[+-]?([0-9]+(\\.[0-9]+)?|\\.[0-9]+)$", raw)) {
      cat("[ERROR] Invalid input. Please enter a valid number.\n")
      next
    }

    num <- suppressWarnings(as.numeric(raw))
    if (is.na(num) || !is.finite(num)) {
      cat("[ERROR] Invalid number. Please try again.\n")
      next
    }

    if (num < min_val || num > max_val) {
      cat(sprintf(
        "[ERROR] Value must be between %s and %s.\n",
        format(min_val, scientific = FALSE),
        format(max_val, scientific = FALSE)
      ))
      next
    }

    return(as.numeric(num))
  }
}

# 2. Auto-ID & Computed Field Helpers ------------------------------------------

#' Generate the next auto-incremented StudentId starting at 2026001L
#'
#' @param df Current student_records data.frame.
#' @return Next unique StudentId as an integer.
generate_next_id <- function(df) {
  if (is.null(df) || nrow(df) == 0 || all(is.na(df$StudentId))) {
    return(2026001L)
  }
  as.integer(max(df$StudentId, na.rm = TRUE) + 1L)
}

#' Compute the weighted FinalAverage (40% Midterm, 60% Final Exam)
#'
#' @param midterm Numeric MidtermGrade value (0-100).
#' @param final_exam Numeric FinalExamGrade value (0-100).
#' @return FinalAverage rounded to 2 decimal places.
compute_final_average <- function(midterm, final_exam) {
  round((midterm * 0.40) + (final_exam * 0.60), 2)
}

#' Determine academic Remarks from FinalAverage
#'
#' @param final_avg Numeric FinalAverage value.
#' @return "Passed" if final_avg >= 75.00, otherwise "Failed".
compute_remarks <- function(final_avg) {
  ifelse(final_avg >= 75.00, "Passed", "Failed")
}
