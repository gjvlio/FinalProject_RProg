print("This is the validation.R")

# ==============================================================================
# CHECKLIST — Developer 2 (R/validation.R)
# ==============================================================================
# Input Validation Helpers:
# [ ] get_non_empty_string(prompt)
#       - Loop until user enters a non-blank string (nzchar(trimws(x))).
# [ ] get_valid_program(prompt)
#       - Accept valid degree programs (BSIT, BSCS, BSIS) using toupper(trimws(x)).
# [ ] get_valid_integer(prompt, min_val, max_val)
#       - Validate YearLevel (1 to 4); reject text, decimals, and out-of-range values.
# [ ] get_valid_numeric(prompt, min_val, max_val)
#       - Validate MidtermGrade (0-100), FinalExamGrade (0-100), AttendanceRate (0-100).
#
# Auto-ID & Computed Field Helpers:
# [ ] generate_next_id(df)
#       - Return 2026001L if nrow(df) == 0, else max(df$StudentId) + 1L.
# [ ] compute_final_average(midterm, final_exam)
#       - Return round((midterm * 0.40) + (final_exam * 0.60), 2).
# [ ] compute_remarks(final_avg)
#       - Return ifelse(final_avg >= 75.00, "Passed", "Failed").
# ==============================================================================
