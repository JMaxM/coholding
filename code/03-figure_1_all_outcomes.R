###
# 03 - Figure 1: All Debt And Savings Outcomes
# 260512
###

source("code/functions/coholding_helpers.R")

# 0 - settings ----

ensure_project_dirs()
obj <- load_coholding_data()
stamp <- format(Sys.Date(), "%y%m%d")

# 1 - build study-level estimates ----

plot_df <- build_full_study_plot_data(obj$data_debt, obj$data_savings)
stopifnot(nrow(plot_df) >= 2)

fit <- stats::lm(
  pooled_savings ~ pooled_debt,
  data = plot_df,
  weights = precision_weight
)
ci <- stats::confint(fit)["pooled_debt", ]

regression_results <- tibble::tibble(
  figure = "Figure 1",
  n_studies = nrow(plot_df),
  slope = unname(stats::coef(fit)["pooled_debt"]),
  ci_lb = unname(ci[1]),
  ci_ub = unname(ci[2]),
  p_value = unname(summary(fit)$coefficients["pooled_debt", "Pr(>|t|)"]),
  r2 = summary(fit)$r.squared
)

# 2 - plot ----

max_abs_x <- max(abs(plot_df$pooled_debt), na.rm = TRUE)
y_min <- min(plot_df$pooled_savings, na.rm = TRUE) - 0.01
y_max <- max(plot_df$pooled_savings, na.rm = TRUE) + 0.01

fig <- ggplot2::ggplot(plot_df, ggplot2::aes(x = pooled_debt, y = pooled_savings)) +
  ggplot2::geom_point(ggplot2::aes(size = precision_weight), color = "#E41A1C", alpha = 0.8) +
  ggplot2::scale_size_continuous(range = c(1.5, 6), guide = "none") +
  ggrepel::geom_text_repel(
    ggplot2::aes(label = author_short),
    size = 3,
    max.overlaps = Inf,
    box.padding = 0.5
  ) +
  ggplot2::geom_hline(yintercept = 0, linetype = "dashed", alpha = 0.5) +
  ggplot2::geom_vline(xintercept = 0, linetype = "dashed", alpha = 0.5) +
  ggplot2::geom_smooth(
    ggplot2::aes(weight = precision_weight),
    method = "lm",
    color = "#377EB8",
    fill = "#377EB8",
    alpha = 0.2
  ) +
  ggplot2::coord_fixed(
    ratio = 1,
    xlim = c(-max_abs_x, max_abs_x),
    ylim = c(y_min, y_max)
  ) +
  ggplot2::theme_bw() +
  ggplot2::theme(
    axis.text = ggplot2::element_text(size = 10),
    axis.title = ggplot2::element_text(size = 11)
  ) +
  ggplot2::labs(
    x = "Study-level effect on debt outcomes (standardized)",
    y = "Study-level effect on savings outcomes (standardized)",
    title = "Study-Level Effects: All Debt and Savings Outcomes"
  )

# 3 - output ----

save_figure(fig, file.path("output/figures", paste0(stamp, "_figure_1_all_outcomes")))
data.table::fwrite(plot_df, "output/tables/figure_1_study_level_estimates.csv")
data.table::fwrite(regression_results, "output/tables/figure_1_regression.csv")

print(fig)
print(regression_results)
