print("This is the analytics_plots.R")

# ==============================================================================
# CHECKLIST — QA & Data Analyst (R/analytics_plots.R)
# ==============================================================================
# [ ] show_summary_stats(df)
#       - Handle empty dataset (and note sd() returns NA when nrow(df) == 1).
#       - Compute and display Overall Statistics:
#           * Total Students, Mean, Median, SD, Min & Max FinalAverage, Passing Rate (%)
#       - Compute and display Per-Program Statistics using dplyr (group_by + summarise).
#
# [ ] generate_plots(df)
#       - Handle empty dataset; ensure plots/ directory exists.
#       - Plot 1: Bar Chart (Passed vs. Failed by Program)
#           * Display with print(p1) AND save to plots/pass_fail_by_program.png (dpi = 300).
#       - Plot 2: Scatter Plot + Regression Trendline (AttendanceRate vs. FinalAverage)
#           * Display with print(p2) AND save to plots/attendance_vs_grade.png (dpi = 300).
#       - Use clear titles, axis labels, legends, and theme_minimal().
# ==============================================================================
