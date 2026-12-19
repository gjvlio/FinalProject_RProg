print("This is the crud.R")

# ==============================================================================
# CHECKLIST — Developer 1 (R/crud.R)
# ==============================================================================
# Note: Reuse Dev 2's helpers from R/validation.R.
#       Functions that modify records MUST return(df).
#
# [ ] add_student(df)
#       - Prompt using get_non_empty_string(), get_valid_program(),
#         get_valid_integer(), and get_valid_numeric().
#       - Auto-populate StudentId (generate_next_id), FinalAverage
#         (compute_final_average), Remarks (compute_remarks), DateRecorded (Sys.Date()).
#       - Append 1-row data.frame via rbind(df, new_row), print confirmation, return(df).
#
# [ ] view_all_students(df)
#       - If nrow(df) == 0, print "No student records found."
#       - Otherwise display all records cleanly with total row count.
#
# [ ] update_student_grades(df)
#       - Handle empty dataset (nrow(df) == 0).
#       - Prompt for StudentId and verify it exists in df$StudentId.
#       - Show current student details, prompt for new MidtermGrade & FinalExamGrade (0-100).
#       - Auto-recalculate FinalAverage and Remarks, print confirmation, return(df).
#
# [ ] delete_student(df)
#       - Handle empty dataset (nrow(df) == 0).
#       - Prompt for StudentId and verify it exists in df$StudentId.
#       - Show matched student's ID/name and ask for Y/N confirmation.
#       - Remove row, reset rownames(df) <- NULL, print confirmation, return(df).
# ==============================================================================
