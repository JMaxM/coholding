###
# 03 - Appendix Figures: Bivariate Random-Effects Checks
# 260512
###

source("code/functions/coholding_helpers.R")

# 0 - settings ----

ensure_project_dirs()
obj <- load_coholding_data()
stamp <- format(Sys.Date(), "%y%m%d")

make_mv_plot <- function(plot_df, title, x_label, y_label) {
  limit <- max(abs(c(plot_df$debt_total, plot_df$savings_total)), na.rm = TRUE) + 0.01

  ggplot2::ggplot(plot_df, ggplot2::aes(x = debt_total, y = savings_total)) +
    ggplot2::geom_point(size = 3, color = "#E41A1C") +
    ggrepel::geom_text_repel(
      ggplot2::aes(label = author_short),
      size = 3,
      max.overlaps = Inf,
      box.padding = 0.5
    ) +
    ggplot2::geom_hline(yintercept = 0, linetype = "dashed", alpha = 0.5) +
    ggplot2::geom_vline(xintercept = 0, linetype = "dashed", alpha = 0.5) +
    ggplot2::geom_smooth(method = "lm", color = "#377EB8", fill = "#377EB8", alpha = 0.2) +
    ggplot2::coord_fixed(ratio = 1, xlim = c(-0.15, 0.15), ylim = c(-0.05, limit)) +
    ggplot2::theme_bw() +
    ggplot2::theme(
      axis.text = ggplot2::element_text(size = 10),
      axis.title = ggplot2::element_text(size = 11)
    ) +
    ggplot2::labs(
      x = x_label,
      y = y_label,
      title = title
    )
}

# 1 - all outcomes ----

mv_all <- fit_mv_re_study_predictions(obj$data_debt, obj$data_savings)
fig_all <- make_mv_plot(
  mv_all$plot_df,
  "Joint Bivariate Random-Effects Estimates: All Debt and Savings Outcomes",
  "Study-level effect on debt outcomes (standardized)",
  "Study-level effect on savings outcomes (standardized)"
)

# 2 - increase outcomes ----

mv_increase <- fit_mv_re_study_predictions(obj$debt_increase, obj$savings_increase)
fig_increase <- make_mv_plot(
  mv_increase$plot_df,
  "Joint Bivariate Random-Effects Estimates: Debt and Savings Increase Outcomes",
  "Study-level effect on debt increase outcomes (standardized)",
  "Study-level effect on savings increase outcomes (standardized)"
)

# 3 - output ----

save_figure(fig_all, file.path("output/figures", paste0(stamp, "_appendix_b1_mv_re_all_outcomes")))
save_figure(fig_increase, file.path("output/figures", paste0(stamp, "_appendix_b2_mv_re_increase_outcomes")))

mv_results <- dplyr::bind_rows(
  mv_all$regression |>
    dplyr::mutate(sample = "All debt and savings outcomes", .before = 1),
  mv_increase$regression |>
    dplyr::mutate(sample = "Debt and savings increase outcomes", .before = 1)
)

data.table::fwrite(mv_all$plot_df, "output/tables/appendix_b1_mv_re_study_estimates.csv")
data.table::fwrite(mv_increase$plot_df, "output/tables/appendix_b2_mv_re_study_estimates.csv")
data.table::fwrite(mv_results, "output/tables/appendix_mv_re_regressions.csv")

print(fig_all)
print(fig_increase)
print(mv_results)
