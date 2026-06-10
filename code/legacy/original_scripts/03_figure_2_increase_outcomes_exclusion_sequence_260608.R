###
# 03 - Figure 2: Debt And Savings Increase Outcomes
# 260512
###

source("code/functions/coholding_helpers.R")

# 0 - settings ----

ensure_project_dirs()
obj <- load_coholding_data()
stamp <- format(Sys.Date(), "%y%m%d")

# 1 - build subset estimates ----

subset_results <- build_increase_subset_results(
  obj$dataset,
  debt_outcomes = obj$debt_outcomes,
  savings_outcomes = obj$savings_outcomes
)

all_results <- subset_results$all_results
pooled_studies <- subset_results$pooled_studies
regressions <- subset_results$regressions

# 2 - plot ----

x_pad <- 0.03
y_pad <- 0.02

min_val_x <- min(pooled_studies$pooled_effect_debt, na.rm = TRUE) - x_pad
max_val_x <- max(pooled_studies$pooled_effect_debt, na.rm = TRUE) + x_pad
min_val_y <- min(pooled_studies$pooled_effect_savings, na.rm = TRUE) - y_pad
max_val_y <- max(pooled_studies$pooled_effect_savings, na.rm = TRUE) + y_pad

line_types <- c(
  "All studies" = "solid",
  "Excl. banks" = "dashed",
  "Excl. for-profit MFIs" = "dotdash",
  "Excl. all FI partners" = "dotted"
)

dot_shapes <- c(
  "Retained (full sample)" = 1,
  "Dropped: banks" = 16,
  "Dropped: for-profit MFIs" = 15,
  "Dropped: non-profit MFIs" = 17
)

label_x_positions <- c(
  "All studies" = 0.28,
  "Excl. banks" = 0.21,
  "Excl. for-profit MFIs" = 0.15,
  "Excl. all FI partners" = 0.08
)

label_y_nudge <- c(
  "All studies" = 0.019,
  "Excl. banks" = 0.020,
  "Excl. for-profit MFIs" = 0.013,
  "Excl. all FI partners" = -0.020
)

reg_summary <- regressions |>
  dplyr::mutate(
    subset = factor(subset, levels = names(FI_EXCLUSIONS)),
    x = unname(label_x_positions[as.character(subset)]),
    y = intercept + slope * x + unname(label_y_nudge[as.character(subset)]),
    label_text = sprintf("slope = %.2f", slope)
  )

discussion_ids <- c(4, 15, 17, 34, 41, 44)
label_studies <- pooled_studies |>
  dplyr::filter(study_id_num %in% discussion_ids)

fig <- ggplot2::ggplot() +
  ggplot2::geom_point(
    data = pooled_studies,
    ggplot2::aes(
      x = pooled_effect_debt,
      y = pooled_effect_savings,
      size = precision_weight,
      shape = dot_group
    ),
    color = "#E41A1C",
    alpha = 0.9,
    stroke = 1
  ) +
  ggplot2::scale_size_continuous(range = c(2, 7), guide = "none") +
  ggplot2::scale_shape_manual(
    values = dot_shapes,
    name = "Study type",
    breaks = names(dot_shapes)
  ) +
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
    data = all_results,
    ggplot2::aes(
      x = pooled_effect_debt,
      y = pooled_effect_savings,
      weight = precision_weight,
      linetype = subset
    ),
    method = "lm",
    se = FALSE,
    linewidth = 1,
    color = "#377EB8"
  ) +
  ggplot2::geom_text(
    data = reg_summary,
    ggplot2::aes(x = x, y = y, label = label_text),
    size = 3.3,
    color = "#377EB8",
    show.legend = FALSE
  ) +
  ggplot2::scale_linetype_manual(values = line_types, name = "Regression") +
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
  ggplot2::guides(
    shape = ggplot2::guide_legend(override.aes = list(size = 4), position = "right"),
    linetype = ggplot2::guide_legend(position = "bottom")
  ) +
  ggplot2::labs(
    x = "Study-level effect on debt increase outcomes (standardized)",
    y = "Study-level effect on savings increase outcomes (standardized)",
    title = "Study-Level Effects: Debt and Savings Increase Outcomes"
  )

# 3 - output ----

save_figure(fig, file.path("output/figures", paste0(stamp, "_figure_2_increase_outcomes")))
data.table::fwrite(all_results, "output/tables/figure_2_all_subset_estimates.csv")
data.table::fwrite(pooled_studies, "output/tables/figure_2_study_level_estimates.csv")
data.table::fwrite(regressions, "output/tables/figure_2_regressions.csv")
saveRDS(subset_results, "temp/figure_2_subset_results.rds")

print(fig)
print(regressions)
