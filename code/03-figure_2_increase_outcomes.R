###
# 03 - Figure 2: Debt And Savings Increase Outcomes
# 260608
###

source("code/functions/coholding_helpers.R")

# 0 - settings ----

ensure_project_dirs()
obj <- load_coholding_data()
stamp <- format(Sys.Date(), "%y%m%d")

# 1 - build binary FI-group estimates ----

fi_results <- build_increase_fi_binary_results(
  obj$dataset,
  debt_outcomes = obj$debt_outcomes,
  savings_outcomes = obj$savings_outcomes
)

pooled_studies <- fi_results$pooled_studies
regressions <- fi_results$regressions
slope_difference <- fi_results$slope_difference

full_sample_fit <- stats::lm(
  pooled_effect_savings ~ pooled_effect_debt,
  data = pooled_studies,
  weights = precision_weight
)
full_sample_ci <- stats::confint(full_sample_fit)["pooled_effect_debt", ]
full_sample_summary <- summary(full_sample_fit)
full_sample_regression <- tibble::tibble(
  sample = "Full increase sample",
  n_studies = nrow(pooled_studies),
  slope = unname(stats::coef(full_sample_fit)["pooled_effect_debt"]),
  intercept = unname(stats::coef(full_sample_fit)["(Intercept)"]),
  ci_lb = unname(full_sample_ci[1]),
  ci_ub = unname(full_sample_ci[2]),
  p_value = unname(full_sample_summary$coefficients["pooled_effect_debt", "Pr(>|t|)"]),
  r2 = full_sample_summary$r.squared
)

# 2 - plot ----

x_pad <- 0.03
y_pad <- 0.02

min_val_x <- min(pooled_studies$pooled_effect_debt, na.rm = TRUE) - x_pad
max_val_x <- max(pooled_studies$pooled_effect_debt, na.rm = TRUE) + x_pad
min_val_y <- min(pooled_studies$pooled_effect_savings, na.rm = TRUE) - y_pad
max_val_y <- max(pooled_studies$pooled_effect_savings, na.rm = TRUE) + y_pad

group_colors <- c(
  "No FI partner" = "#E41A1C",
  "Any FI partner" = "#377EB8"
)

group_shapes <- c(
  "No FI partner" = 1,
  "Any FI partner" = 16
)

group_linetypes <- c(
  "No FI partner" = "dotted",
  "Any FI partner" = "solid"
)

discussion_ids <- c(41, 44)
label_studies <- pooled_studies |>
  dplyr::filter(study_id_num %in% discussion_ids)

fig <- ggplot2::ggplot() +
  ggplot2::geom_point(
    data = pooled_studies,
    ggplot2::aes(
      x = pooled_effect_debt,
      y = pooled_effect_savings,
      size = precision_weight,
      shape = fi_group,
      color = fi_group
    ),
    alpha = 0.9,
    stroke = 1
  ) +
  ggplot2::scale_size_continuous(range = c(2, 7), guide = "none") +
  ggplot2::scale_shape_manual(values = group_shapes, name = NULL) +
  ggplot2::scale_color_manual(values = group_colors, name = NULL) +
  ggrepel::geom_text_repel(
    data = label_studies,
    ggplot2::aes(
      x = pooled_effect_debt,
      y = pooled_effect_savings,
      label = author_short
    ),
    size = 3,
    box.padding = 1.1,
    point.padding = 0.9,
    force = 8,
    force_pull = 0.2,
    min.segment.length = 0,
    segment.color = "grey50",
    segment.size = 0.5,
    max.overlaps = Inf,
    show.legend = FALSE
  ) +
  ggplot2::geom_smooth(
    data = pooled_studies,
    ggplot2::aes(
      x = pooled_effect_debt,
      y = pooled_effect_savings,
      weight = precision_weight
    ),
    method = "lm",
    se = FALSE,
    linewidth = 0.9,
    color = "grey45",
    linetype = "longdash",
    show.legend = FALSE
  ) +
  ggplot2::geom_smooth(
    data = pooled_studies,
    ggplot2::aes(
      x = pooled_effect_debt,
      y = pooled_effect_savings,
      weight = precision_weight,
      color = fi_group,
      linetype = fi_group
    ),
    method = "lm",
    se = FALSE,
    linewidth = 1,
    show.legend = TRUE
  ) +
  ggplot2::scale_linetype_manual(values = group_linetypes, name = NULL) +
  ggplot2::geom_hline(yintercept = 0, linetype = "dashed", alpha = 0.5) +
  ggplot2::geom_vline(xintercept = 0, linetype = "dashed", alpha = 0.5) +
  ggplot2::coord_fixed(
    ratio = 1,
    xlim = c(min_val_x, max_val_x),
    ylim = c(min_val_y, max_val_y)
  ) +
  ggplot2::theme_bw() +
  ggplot2::theme(
    axis.text = ggplot2::element_text(size = 10),
    axis.title = ggplot2::element_text(size = 11),
    legend.title = ggplot2::element_text(size = 10),
    legend.text = ggplot2::element_text(size = 9)
  ) +
  ggplot2::labs(
    x = "Study-level effect on debt increase outcomes (standardized)",
    y = "Study-level effect on savings increase outcomes (standardized)",
    title = "Study-Level Effects: Debt and Savings Increase Outcomes"
  )

# 3 - output ----

save_figure(fig, file.path("output/figures", paste0(stamp, "_figure_2_increase_outcomes")))
data.table::fwrite(pooled_studies, "output/tables/figure_2_study_level_estimates.csv")
data.table::fwrite(regressions, "output/tables/figure_2_regressions.csv")
data.table::fwrite(full_sample_regression, "output/tables/figure_2_full_sample_regression.csv")
data.table::fwrite(slope_difference, "output/tables/figure_2_fi_binary_slope_difference.csv")
data.table::fwrite(fi_results$interaction_model, "output/tables/figure_2_fi_binary_interaction_model.csv")
saveRDS(fi_results, "temp/figure_2_fi_binary_results.rds")

print(fig)
print(regressions)
print(full_sample_regression)
print(slope_difference)
