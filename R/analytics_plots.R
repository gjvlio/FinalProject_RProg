# ==============================================================================
# CHECKLIST — QA & Data Analyst (R/analytics_plots.R)
# ==============================================================================

#' Compute and display overall and per-program descriptive statistics
#'
#' @param df Current student_records data.frame.
#' @return Invisible NULL (read-only; does not modify student_records).
show_summary_stats <- function(df) {
  if (is.null(df) || nrow(df) == 0) {
    cat("\n[NOTICE] No student records found. Add or load records to view statistics.\n")
    return(invisible(NULL))
  }

  cat("\n============================================================\n")
  cat("             DESCRIPTIVE STATISTICAL SUMMARY                \n")
  cat("============================================================\n")

  overall_stats <- df %>%
    dplyr::summarise(
      TotalStudents  = dplyr::n(),
      MeanAverage    = round(mean(FinalAverage, na.rm = TRUE), 2),
      MedianAverage  = round(stats::median(FinalAverage, na.rm = TRUE), 2),
      StdDev         = round(stats::sd(FinalAverage, na.rm = TRUE), 2),
      MinAverage     = round(min(FinalAverage, na.rm = TRUE), 2),
      MaxAverage     = round(max(FinalAverage, na.rm = TRUE), 2),
      PassingRatePct = round(mean(Remarks == "Passed", na.rm = TRUE) * 100, 2)
    )

  overall_df <- as.data.frame(overall_stats)
  cat("\n--- Overall Statistics ---\n")
  print(overall_df, row.names = FALSE)

  if (nrow(df) == 1) {
    cat("\n[NOTE] Standard deviation (StdDev) is NA when only 1 record exists.\n")
  }

  program_stats <- df %>%
    dplyr::group_by(Program) %>%
    dplyr::summarise(
      TotalStudents  = dplyr::n(),
      MeanAverage    = round(mean(FinalAverage, na.rm = TRUE), 2),
      MedianAverage  = round(stats::median(FinalAverage, na.rm = TRUE), 2),
      StdDev         = round(stats::sd(FinalAverage, na.rm = TRUE), 2),
      MinAverage     = round(min(FinalAverage, na.rm = TRUE), 2),
      MaxAverage     = round(max(FinalAverage, na.rm = TRUE), 2),
      PassingRatePct = round(mean(Remarks == "Passed", na.rm = TRUE) * 100, 2),
      .groups        = "drop"
    )

  program_df <- as.data.frame(program_stats)
  cat("\n--- Per-Program Statistics ---\n")
  print(program_df, row.names = FALSE)
  cat("============================================================\n")

  if (interactive()) {
    tryCatch(View(overall_df, "Summary Stats - Overall"), error = function(e) NULL)
    tryCatch(View(program_df, "Summary Stats - Per Program"), error = function(e) NULL)
  }

  invisible(NULL)
}

#' Generate, display, and save ggplot2 visualizations in plots/
#'
#' @param df Current student_records data.frame.
#' @return Invisible NULL (read-only; saves PNGs to plots/).
generate_plots <- function(df) {
  if (is.null(df) || nrow(df) == 0) {
    cat("\n[NOTICE] No student records found. Add or load records to generate plots.\n")
    return(invisible(NULL))
  }

  if (!dir.exists("plots")) {
    dir.create("plots", recursive = TRUE, showWarnings = FALSE)
  }

  plot_df <- df
  plot_df$Remarks <- factor(plot_df$Remarks, levels = c("Passed", "Failed"))

  # Plot 1: Bar Chart — Passed vs. Failed by Program
  p1 <- ggplot2::ggplot(
    plot_df,
    ggplot2::aes(x = Program, fill = Remarks)
  ) +
    ggplot2::geom_bar(
      position = ggplot2::position_dodge(preserve = "single"),
      width = 0.7
    ) +
    ggplot2::scale_fill_manual(
      values = c("Passed" = "#2E7D32", "Failed" = "#C62828"),
      drop = FALSE
    ) +
    ggplot2::labs(
      title = "Student Pass vs. Fail Distribution by Program",
      subtitle = sprintf("Based on %d student record(s) (Passing Threshold: 75.00)", nrow(plot_df)),
      x = "Degree Program",
      y = "Number of Students",
      fill = "Remarks"
    ) +
    ggplot2::theme_minimal(base_size = 12) +
    ggplot2::theme(
      plot.title = ggplot2::element_text(face = "bold"),
      panel.grid.major.x = ggplot2::element_blank()
    )

  print(p1)
  plot1_path <- "plots/pass_fail_by_program.png"
  ggplot2::ggsave(
    filename = plot1_path,
    plot = p1,
    width = 8,
    height = 5,
    dpi = 300,
    bg = "white"
  )

  # Plot 2: Scatter Plot + Regression Trendline — AttendanceRate vs. FinalAverage
  p2 <- ggplot2::ggplot(
    plot_df,
    ggplot2::aes(x = AttendanceRate, y = FinalAverage)
  ) +
    ggplot2::geom_point(
      ggplot2::aes(color = Remarks),
      size = 3.2,
      alpha = 0.85
    ) +
    ggplot2::scale_color_manual(
      values = c("Passed" = "#2E7D32", "Failed" = "#C62828"),
      drop = FALSE
    ) +
    ggplot2::geom_hline(
      yintercept = 75.00,
      linetype = "dashed",
      color = "gray50"
    )

  if (nrow(plot_df) >= 2) {
    p2 <- p2 + ggplot2::geom_smooth(
      method = "lm",
      se = TRUE,
      color = "#1565C0",
      fill = "#90CAF9",
      alpha = 0.25
    )
  }

  p2 <- p2 +
    ggplot2::labs(
      title = "Attendance Rate vs. Final Average Grade",
      subtitle = "With linear regression trendline and 75.00 passing threshold",
      x = "Attendance Rate (%)",
      y = "Final Average Grade",
      color = "Remarks"
    ) +
    ggplot2::theme_minimal(base_size = 12) +
    ggplot2::theme(
      plot.title = ggplot2::element_text(face = "bold")
    )

  print(p2)
  plot2_path <- "plots/attendance_vs_grade.png"
  ggplot2::ggsave(
    filename = plot2_path,
    plot = p2,
    width = 8,
    height = 5,
    dpi = 300,
    bg = "white"
  )

  cat(sprintf("\n[SUCCESS] Plots displayed and saved to:\n  - %s\n  - %s\n", plot1_path, plot2_path))
  invisible(NULL)
}
