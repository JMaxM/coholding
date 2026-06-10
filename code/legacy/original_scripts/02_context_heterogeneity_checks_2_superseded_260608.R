###
# 02 - Context Heterogeneity Checks
# 260601
###

source("code/functions/coholding_helpers.R")

# 0 - settings ----

ensure_project_dirs()
obj <- load_coholding_data()
stamp <- format(Sys.Date(), "%y%m%d")

first_nonmissing <- function(x) {
  x <- as.character(x)
  x <- x[!is.na(x) & nzchar(x)]
  if (length(x) == 0) {
    return(NA_character_)
  }
  x[[1]]
}

derive_region_group <- function(country) {
  dplyr::case_when(
    country %in% c(
      "Ethiopia",
      "Malawi",
      "Mozambique",
      "Nigeria",
      "Rwanda",
      "South Africa",
      "Uganda"
    ) ~ "Sub-Saharan Africa",
    country %in% c(
      "Brazil",
      "Colombia",
      "Mexico",
      "Peru"
    ) ~ "Latin America and Caribbean",
    country %in% c(
      "India",
      "Pakistan"
    ) ~ "South Asia",
    country %in% c(
      "Indonesia",
      "Philippines"
    ) ~ "East Asia and Pacific",
    country %in% c(
      "Qatar",
      "United Kingdom",
      "USA"
    ) ~ "High-income / other",
    TRUE ~ "Other / unmapped"
  )
}

make_study_context <- function(dt) {
  data.table::as.data.table(dt)[
    ,
    .(
      country = first_nonmissing(country),
      country_income = first_nonmissing(country_income)
    ),
    by = study_id
  ] |>
    dplyr::mutate(
      study_id = as.character(study_id),
      country_income = factor(
        country_income,
        levels = c("low", "lower middle", "upper middle", "high")
      ),
      region_group = factor(
        derive_region_group(country),
        levels = c(
          "Sub-Saharan Africa",
          "Latin America and Caribbean",
          "South Asia",
          "East Asia and Pacific",
          "High-income / other",
          "Other / unmapped"
        )
      )
    )
}

make_analysis_pair_data <- function(obj) {
  all_outcomes <- build_full_study_plot_data(obj$data_debt, obj$data_savings) |>
    dplyr::transmute(
      sample = "All debt and savings outcomes",
      study_id = as.character(study_id),
      author_short,
      debt_effect = pooled_debt,
      savings_effect = pooled_savings,
      se_debt,
      se_savings,
      precision_weight
    )

  increase_results <- build_increase_subset_results(
    obj$dataset,
    debt_outcomes = obj$debt_outcomes,
    savings_outcomes = obj$savings_outcomes
  )

  increase_outcomes <- increase_results$results_list[["All studies"]] |>
    dplyr::transmute(
      sample = "Debt and savings increase outcomes",
      study_id = as.character(study_id),
      author_short,
      debt_effect = pooled_effect_debt,
      savings_effect = pooled_effect_savings,
      se_debt = pooled_se_debt,
      se_savings = pooled_se_savings,
      precision_weight
    )

  dplyr::bind_rows(all_outcomes, increase_outcomes)
}

fit_slope_model <- function(df, formula, model, context_var = NA_character_) {
  fit <- stats::lm(formula, data = df, weights = precision_weight)
  slope_ci <- stats::confint(fit)["debt_effect", ]
  slope_tab <- summary(fit)$coefficients["debt_effect", ]
  n_groups <- if (!is.na(context_var)) {
    dplyr::n_distinct(df[[context_var]])
  } else {
    NA_integer_
  }

  tibble::tibble(
    model = model,
    n_studies = nrow(df),
    n_groups = n_groups,
    slope = unname(stats::coef(fit)["debt_effect"]),
    ci_lb = unname(slope_ci[1]),
    ci_ub = unname(slope_ci[2]),
    p_value = unname(slope_tab[["Pr(>|t|)"]]),
    r2 = summary(fit)$r.squared,
    adjusted_r2 = summary(fit)$adj.r.squared
  )
}

make_composition <- function(dt, sample_label, study_context) {
  effects <- data.table::as.data.table(dt) |>
    dplyr::mutate(study_id = as.character(study_id)) |>
    dplyr::select(-dplyr::any_of(c("country", "country_income", "region_group"))) |>
    dplyr::left_join(study_context, by = "study_id")

  by_income <- effects |>
    dplyr::count(country_income, name = "n_effects") |>
    dplyr::left_join(
      effects |>
        dplyr::distinct(study_id, country_income) |>
        dplyr::count(country_income, name = "n_studies"),
      by = "country_income"
    ) |>
    dplyr::transmute(
      sample = sample_label,
      dimension = "Country income",
      group = as.character(country_income),
      n_studies,
      n_effects
    )

  by_region <- effects |>
    dplyr::count(region_group, name = "n_effects") |>
    dplyr::left_join(
      effects |>
        dplyr::distinct(study_id, region_group) |>
        dplyr::count(region_group, name = "n_studies"),
      by = "region_group"
    ) |>
    dplyr::transmute(
      sample = sample_label,
      dimension = "Region",
      group = as.character(region_group),
      n_studies,
      n_effects
    )

  dplyr::bind_rows(by_income, by_region) |>
    dplyr::arrange(sample, dimension, group)
}

# 1 - build context and paired study-level data ----

study_context <- make_study_context(obj$data)
pair_data <- make_analysis_pair_data(obj) |>
  dplyr::left_join(study_context, by = "study_id") |>
  dplyr::filter(
    is.finite(debt_effect),
    is.finite(savings_effect),
    is.finite(precision_weight),
    precision_weight > 0,
    !is.na(country_income),
    !is.na(region_group)
  ) |>
  dplyr::mutate(
    country_income = droplevels(country_income),
    region_group = droplevels(region_group)
  )

# 2 - estimate compact adjustment checks ----

context_adjusted_slopes <- pair_data |>
  dplyr::group_by(sample) |>
  dplyr::group_modify(function(df, key) {
    dplyr::bind_rows(
      fit_slope_model(
        df,
        savings_effect ~ debt_effect,
        "Baseline WLS"
      ),
      fit_slope_model(
        df,
        savings_effect ~ debt_effect + country_income,
        "Adjusted for country income",
        "country_income"
      ),
      fit_slope_model(
        df,
        savings_effect ~ debt_effect + region_group,
        "Adjusted for region",
        "region_group"
      )
    )
  }) |>
  dplyr::ungroup()

# 3 - describe sample composition ----

context_sample_composition <- dplyr::bind_rows(
  make_composition(
    obj$data,
    "All debt and savings outcomes",
    study_context
  ),
  make_composition(
    obj$data_24,
    "Debt and savings increase outcomes",
    study_context
  )
)

# 4 - figures ----

slope_plot_data <- context_adjusted_slopes |>
  dplyr::mutate(
    sample = factor(
      sample,
      levels = c(
        "All debt and savings outcomes",
        "Debt and savings increase outcomes"
      )
    ),
    model_label = dplyr::case_when(
      model == "Baseline WLS" ~ "Baseline",
      model == "Adjusted for country income" ~ "Income adjusted",
      model == "Adjusted for region" ~ "Region adjusted",
      TRUE ~ model
    ),
    model_label = factor(
      model_label,
      levels = c("Region adjusted", "Income adjusted", "Baseline")
    )
  )

fig_context_slopes <- ggplot2::ggplot(
  slope_plot_data,
  ggplot2::aes(x = slope, y = model_label)
) +
  ggplot2::geom_vline(xintercept = 0, linetype = "dashed", alpha = 0.5) +
  ggplot2::geom_errorbar(
    ggplot2::aes(xmin = ci_lb, xmax = ci_ub),
    orientation = "y",
    width = 0.15,
    color = "#377EB8"
  ) +
  ggplot2::geom_point(size = 2.5, color = "#E41A1C") +
  ggplot2::facet_wrap(~sample, ncol = 1) +
  ggplot2::theme_bw() +
  ggplot2::theme(
    axis.text = ggplot2::element_text(size = 10),
    axis.title = ggplot2::element_text(size = 11),
    strip.text = ggplot2::element_text(size = 10)
  ) +
  ggplot2::labs(
    x = "WLS slope: savings effect on debt effect",
    y = NULL,
    title = "Context-Adjusted Study-Level Slopes"
  )

composition_plot_data <- context_sample_composition |>
  dplyr::mutate(
    sample = factor(
      sample,
      levels = c(
        "All debt and savings outcomes",
        "Debt and savings increase outcomes"
      )
    ),
    dimension = factor(dimension, levels = c("Country income", "Region")),
    group_label = stringr::str_wrap(group, width = 24)
  )

fig_context_composition <- ggplot2::ggplot(
  composition_plot_data,
  ggplot2::aes(x = n_studies, y = stats::reorder(group_label, n_studies), fill = sample)
) +
  ggplot2::geom_col(position = ggplot2::position_dodge(width = 0.75), width = 0.65) +
  ggplot2::facet_wrap(~dimension, scales = "free_y", ncol = 1) +
  ggplot2::scale_fill_brewer(palette = "Set1", name = NULL) +
  ggplot2::theme_bw() +
  ggplot2::theme(
    axis.text = ggplot2::element_text(size = 10),
    axis.title = ggplot2::element_text(size = 11),
    legend.position = "bottom",
    legend.text = ggplot2::element_text(size = 9),
    strip.text = ggplot2::element_text(size = 10)
  ) +
  ggplot2::labs(
    x = "Number of studies",
    y = NULL,
    title = "Sample Composition by Income Group and Region"
  )

# 5 - output ----

data.table::fwrite(
  context_adjusted_slopes,
  "output/tables/context_adjusted_slopes_v2.csv"
)
data.table::fwrite(
  context_sample_composition,
  "output/tables/context_sample_composition_v2.csv"
)

save_figure(
  fig_context_slopes,
  file.path("output/figures", paste0(stamp, "_context_adjusted_slopes_v2")),
  width = 8,
  height = 5
)
save_figure(
  fig_context_composition,
  file.path("output/figures", paste0(stamp, "_context_sample_composition_v2")),
  width = 8,
  height = 6
)

cat("\nContext-adjusted WLS slopes\n")
print(context_adjusted_slopes)

cat("\nSample composition by income and region\n")
print(as.data.frame(context_sample_composition))

cat("\nFigures saved to output/figures\n")
cat(file.path("output/figures", paste0(stamp, "_context_adjusted_slopes_v2.pdf")), "\n")
cat(file.path("output/figures", paste0(stamp, "_context_sample_composition_v2.pdf")), "\n")
