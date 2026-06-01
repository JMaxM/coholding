###
# 02 - Context Heterogeneity Checks: Region And Income Level
# 260601
#
# Referee robustness request: assess whether the study-level savings-debt
# (co-holding) association is sensitive to regional heterogeneity and to
# country income level.
#
# Design notes / caveats:
#   - Region and income are study-level constants, so all context analyses
#     operate on the 36-study (all outcomes) and 24-study (increase) samples.
#   - Subgroups are small (esp. by region and in the increase sample). Results
#     are reported as qualitative robustness, not precise subgroup estimates.
#   - The baseline model is the precision-weighted WLS of study savings effects
#     on study debt effects (same specification as Figure 1 / Figure 2).
###

source("code/functions/coholding_helpers.R")

# 0 - settings ----

ensure_project_dirs()
obj <- load_coholding_data()
stamp <- format(Sys.Date(), "%y%m%d")

# Map countries to broad World Bank-style regions. High-income economies
# (USA, UK, Qatar) are pooled into a single "High-income / other" group
# because each contributes few studies.
REGION_MAP <- c(
  "Uganda" = "Sub-Saharan Africa",
  "Rwanda" = "Sub-Saharan Africa",
  "South Africa" = "Sub-Saharan Africa",
  "Mozambique" = "Sub-Saharan Africa",
  "Malawi" = "Sub-Saharan Africa",
  "Nigeria" = "Sub-Saharan Africa",
  "Ethiopia" = "Sub-Saharan Africa",
  "Colombia" = "Latin America and Caribbean",
  "Peru" = "Latin America and Caribbean",
  "Mexico" = "Latin America and Caribbean",
  "Brazil" = "Latin America and Caribbean",
  "India" = "South Asia",
  "Pakistan" = "South Asia",
  "Indonesia" = "East Asia and Pacific",
  "Philippines" = "East Asia and Pacific",
  "USA" = "High-income / other",
  "United Kingdom" = "High-income / other",
  "Qatar" = "High-income / other"
)

INCOME_LEVELS <- c("low", "lower middle", "upper middle", "high")
REGION_LEVELS <- c(
  "Sub-Saharan Africa",
  "Latin America and Caribbean",
  "South Asia",
  "East Asia and Pacific",
  "High-income / other"
)

# 1 - helpers ----

# Study-level precision-weighted estimates for a debt frame and a savings
# frame, merged to one row per study, with region/income attached.
build_context_study_data <- function(debt_df, savings_df) {
  debt <- study_ivw(debt_df) |>
    dplyr::rename(pooled_debt = pooled, se_debt = se)
  savings <- study_ivw(savings_df) |>
    dplyr::rename(pooled_savings = pooled, se_savings = se)

  merged <- dplyr::inner_join(debt, savings, by = c("study_id", "author_short")) |>
    dplyr::mutate(precision_weight = 1 / (se_debt^2 + se_savings^2))

  # study-level context labels from the debt frame (constant within study)
  ctx <- data.table::as.data.table(debt_df)[, .SD[1], by = study_id][
    , .(
      study_id = as.character(study_id),
      country = as.character(country),
      country_income = as.character(country_income)
    )
  ]

  merged |>
    dplyr::left_join(ctx, by = "study_id") |>
    dplyr::mutate(
      region = unname(REGION_MAP[country]),
      country_income = factor(country_income, levels = INCOME_LEVELS),
      region = factor(region, levels = REGION_LEVELS)
    )
}

# Baseline WLS plus the same model adjusted for a grouping factor (group
# fixed effects). Reports the debt slope in each specification.
fit_adjusted_slopes <- function(df, sample_label) {
  base <- stats::lm(pooled_savings ~ pooled_debt, data = df, weights = precision_weight)
  inc  <- stats::lm(pooled_savings ~ pooled_debt + country_income, data = df, weights = precision_weight)
  reg  <- stats::lm(pooled_savings ~ pooled_debt + region, data = df, weights = precision_weight)

  grab <- function(fit, model_label, n_groups) {
    ci <- stats::confint(fit)["pooled_debt", ]
    s <- summary(fit)
    tibble::tibble(
      sample = sample_label,
      model = model_label,
      n_studies = nrow(fit$model),
      n_groups = n_groups,
      slope = unname(stats::coef(fit)["pooled_debt"]),
      ci_lb = unname(ci[1]),
      ci_ub = unname(ci[2]),
      p_value = unname(s$coefficients["pooled_debt", "Pr(>|t|)"]),
      r2 = s$r.squared,
      adjusted_r2 = s$adj.r.squared
    )
  }

  dplyr::bind_rows(
    grab(base, "Baseline WLS", NA_integer_),
    grab(inc, "Adjusted for country income", dplyr::n_distinct(df$country_income)),
    grab(reg, "Adjusted for region", dplyr::n_distinct(df$region))
  )
}

# Test whether the debt slope differs across groups: slope x group
# interaction, with a joint F-test against the no-interaction model.
fit_moderation_test <- function(df, group_var, sample_label, dim_label) {
  df <- df |>
    dplyr::mutate(.grp = droplevels(factor(.data[[group_var]]))) |>
    dplyr::filter(!is.na(.grp))

  if (dplyr::n_distinct(df$.grp) < 2) {
    return(tibble::tibble())
  }

  no_int <- stats::lm(pooled_savings ~ pooled_debt + .grp, data = df, weights = precision_weight)
  with_int <- stats::lm(pooled_savings ~ pooled_debt * .grp, data = df, weights = precision_weight)
  av <- stats::anova(no_int, with_int)

  tibble::tibble(
    sample = sample_label,
    dimension = dim_label,
    n_studies = nrow(df),
    n_groups = dplyr::n_distinct(df$.grp),
    df_num = av$Df[2],
    df_den = av$Res.Df[2],
    f_stat = av$F[2],
    p_value = av$`Pr(>F)`[2]
  )
}

# Per-subgroup debt slopes (where a subgroup has enough studies to fit a line).
fit_subgroup_slopes <- function(df, group_var, sample_label, dim_label, min_studies = 4) {
  df <- df |>
    dplyr::mutate(.grp = as.character(.data[[group_var]])) |>
    dplyr::filter(!is.na(.grp))

  groups <- df |>
    dplyr::count(.grp) |>
    dplyr::filter(n >= min_studies) |>
    dplyr::pull(.grp)

  purrr::map_dfr(groups, function(g) {
    sub <- df |> dplyr::filter(.grp == g)
    fit <- stats::lm(pooled_savings ~ pooled_debt, data = sub, weights = precision_weight)
    ci <- suppressWarnings(stats::confint(fit)["pooled_debt", ])
    s <- summary(fit)
    tibble::tibble(
      sample = sample_label,
      dimension = dim_label,
      group = g,
      n_studies = nrow(sub),
      slope = unname(stats::coef(fit)["pooled_debt"]),
      ci_lb = unname(ci[1]),
      ci_ub = unname(ci[2]),
      p_value = unname(s$coefficients["pooled_debt", "Pr(>|t|)"]),
      r2 = s$r.squared
    )
  })
}

# Pooled domain effects (RVE) within a context group, for debt and savings.
domain_effects_by_group <- function(debt_df, savings_df, group_var, sample_label, dim_label, min_studies = 2) {
  classify <- function(d) {
    dd <- data.table::as.data.table(d)
    dd[, study_id := as.character(study_id)]
    if (group_var == "region") {
      dd[, grp := unname(REGION_MAP[as.character(country)])]
    } else {
      dd[, grp := as.character(country_income)]
    }
    dd[!is.na(grp)]
  }
  debt <- classify(debt_df)
  savings <- classify(savings_df)
  groups <- sort(unique(c(debt$grp, savings$grp)))

  purrr::map_dfr(groups, function(g) {
    out <- list()
    for (dom in c("Debt", "Savings")) {
      d <- if (dom == "Debt") debt[grp == g] else savings[grp == g]
      d <- d[is.finite(yi) & is.finite(vi) & vi > 0]
      n_st <- data.table::uniqueN(d$study_id)
      if (n_st >= min_studies && nrow(d) >= 2) {
        est <- tryCatch(fit_domain_rve(d, dom), error = function(e) NULL)
        if (!is.null(est)) {
          est$sample <- sample_label
          est$dimension <- dim_label
          est$group <- g
          out[[dom]] <- est
        }
      }
    }
    dplyr::bind_rows(out)
  })
}

# 2 - assemble study-level samples ----

all_df <- build_context_study_data(obj$data_debt, obj$data_savings)
inc_df <- build_context_study_data(obj$debt_increase, obj$savings_increase)

samples <- list(
  "All debt and savings outcomes" = list(
    df = all_df, debt = obj$data_debt, savings = obj$data_savings
  ),
  "Debt and savings increase outcomes" = list(
    df = inc_df, debt = obj$debt_increase, savings = obj$savings_increase
  )
)

# 3 - sample composition ----

composition <- purrr::map_dfr(names(samples), function(lbl) {
  s <- samples[[lbl]]
  debt <- data.table::as.data.table(s$debt)
  savings <- data.table::as.data.table(s$savings)
  both <- data.table::rbindlist(list(debt, savings), fill = TRUE)
  both[, study_id := as.character(study_id)]
  both[, region := unname(REGION_MAP[as.character(country)])]
  both[, income := as.character(country_income)]

  inc <- both[!is.na(income), .(n_studies = data.table::uniqueN(study_id), n_effects = .N), by = income][
    , .(sample = lbl, dimension = "Country income", group = income, n_studies, n_effects)
  ][order(match(group, INCOME_LEVELS))]

  reg <- both[!is.na(region), .(n_studies = data.table::uniqueN(study_id), n_effects = .N), by = region][
    , .(sample = lbl, dimension = "Region", group = region, n_studies, n_effects)
  ][order(match(group, REGION_LEVELS))]

  data.table::rbindlist(list(inc, reg))
})

# 4 - adjusted slopes, moderation tests, subgroup slopes, domain effects ----

adjusted_slopes <- purrr::map_dfr(names(samples), function(lbl) {
  fit_adjusted_slopes(samples[[lbl]]$df, lbl)
})

moderation_tests <- purrr::map_dfr(names(samples), function(lbl) {
  df <- samples[[lbl]]$df
  dplyr::bind_rows(
    fit_moderation_test(df, "country_income", lbl, "Country income"),
    fit_moderation_test(df, "region", lbl, "Region")
  )
})

subgroup_slopes <- purrr::map_dfr(names(samples), function(lbl) {
  df <- samples[[lbl]]$df
  dplyr::bind_rows(
    fit_subgroup_slopes(df, "country_income", lbl, "Country income"),
    fit_subgroup_slopes(df, "region", lbl, "Region")
  )
})

domain_effects <- purrr::map_dfr(names(samples), function(lbl) {
  s <- samples[[lbl]]
  dplyr::bind_rows(
    domain_effects_by_group(s$debt, s$savings, "country_income", lbl, "Country income"),
    domain_effects_by_group(s$debt, s$savings, "region", lbl, "Region")
  )
}) |>
  dplyr::select(sample, dimension, group, outcome, method, estimate, se,
                ci_lb, ci_ub, n_effects, n_studies)

# 5 - write tables ----

data.table::fwrite(composition, "output/tables/context_sample_composition.csv")
data.table::fwrite(adjusted_slopes, "output/tables/context_adjusted_slopes.csv")
data.table::fwrite(moderation_tests, "output/tables/context_moderation_tests.csv")
data.table::fwrite(subgroup_slopes, "output/tables/context_subgroup_slopes.csv")
data.table::fwrite(domain_effects, "output/tables/context_domain_effects.csv")

# 6 - figures ----

# 6a - sample composition (studies per group, both samples) ----
comp_plot_df <- composition |>
  dplyr::mutate(
    group = factor(group, levels = c(INCOME_LEVELS, REGION_LEVELS)),
    sample = factor(sample, levels = names(samples))
  )

fig_comp <- ggplot2::ggplot(comp_plot_df, ggplot2::aes(x = group, y = n_studies, fill = sample)) +
  ggplot2::geom_col(position = ggplot2::position_dodge(width = 0.8), width = 0.7) +
  ggplot2::geom_text(
    ggplot2::aes(label = n_studies),
    position = ggplot2::position_dodge(width = 0.8),
    vjust = -0.3, size = 3
  ) +
  ggplot2::facet_wrap(~dimension, scales = "free_x") +
  ggplot2::scale_fill_manual(values = c("#377EB8", "#E41A1C"), name = NULL) +
  ggplot2::theme_bw() +
  ggplot2::theme(
    axis.text.x = ggplot2::element_text(angle = 35, hjust = 1, size = 9),
    legend.position = "top"
  ) +
  ggplot2::labs(
    x = NULL, y = "Number of studies",
    title = "Sample composition by country income and region"
  )

save_figure(fig_comp, file.path("output/figures", paste0(stamp, "_context_sample_composition")),
            width = 12, height = 6)

# 6b - faceted co-holding scatter by income and by region (all outcomes) ----
make_scatter <- function(df, group_var, title) {
  d <- df |> dplyr::mutate(.grp = .data[[group_var]]) |> dplyr::filter(!is.na(.grp))
  ggplot2::ggplot(d, ggplot2::aes(x = pooled_debt, y = pooled_savings)) +
    ggplot2::geom_hline(yintercept = 0, linetype = "dashed", alpha = 0.4) +
    ggplot2::geom_vline(xintercept = 0, linetype = "dashed", alpha = 0.4) +
    ggplot2::geom_point(ggplot2::aes(size = precision_weight), color = "#E41A1C", alpha = 0.75) +
    ggplot2::geom_smooth(
      ggplot2::aes(weight = precision_weight),
      method = "lm", se = TRUE, color = "#377EB8", fill = "#377EB8", alpha = 0.2
    ) +
    ggplot2::scale_size_continuous(range = c(1.5, 5), guide = "none") +
    ggplot2::facet_wrap(~.grp, scales = "free") +
    ggplot2::theme_bw() +
    ggplot2::labs(
      x = "Study-level debt effect (standardized)",
      y = "Study-level savings effect (standardized)",
      title = title
    )
}

fig_inc <- make_scatter(all_df, "country_income",
                        "Co-holding association by country income (all outcomes)")
fig_reg <- make_scatter(all_df, "region",
                        "Co-holding association by region (all outcomes)")

save_figure(fig_inc, file.path("output/figures", paste0(stamp, "_context_scatter_income")),
            width = 11, height = 8)
save_figure(fig_reg, file.path("output/figures", paste0(stamp, "_context_scatter_region")),
            width = 12, height = 8)

# increase-only subsample (24 studies; small per-facet cells, interpret with care)
fig_inc_increase <- make_scatter(inc_df, "country_income",
                        "Co-holding association by country income (increase outcomes)")
fig_reg_increase <- make_scatter(inc_df, "region",
                        "Co-holding association by region (increase outcomes)")

save_figure(fig_inc_increase,
            file.path("output/figures", paste0(stamp, "_context_scatter_income_increase")),
            width = 11, height = 8)
save_figure(fig_reg_increase,
            file.path("output/figures", paste0(stamp, "_context_scatter_region_increase")),
            width = 12, height = 8)

# 6c - adjusted + subgroup slope coefficient plot ----
slope_plot_df <- dplyr::bind_rows(
  adjusted_slopes |>
    dplyr::transmute(sample, label = model, slope, ci_lb, ci_ub, kind = "Pooled / adjusted"),
  subgroup_slopes |>
    dplyr::transmute(sample, label = paste0(dimension, ": ", group), slope, ci_lb, ci_ub,
                     kind = "Subgroup")
) |>
  dplyr::mutate(sample = factor(sample, levels = names(samples)))

fig_slopes <- ggplot2::ggplot(
  slope_plot_df,
  ggplot2::aes(x = slope, y = label, color = kind)
) +
  ggplot2::geom_vline(xintercept = 0, linetype = "dashed", alpha = 0.5) +
  ggplot2::geom_errorbarh(ggplot2::aes(xmin = ci_lb, xmax = ci_ub), height = 0.2) +
  ggplot2::geom_point(size = 2) +
  ggplot2::facet_wrap(~sample, scales = "free_x") +
  ggplot2::scale_color_manual(values = c("Pooled / adjusted" = "#377EB8", "Subgroup" = "#E41A1C"),
                              name = NULL) +
  ggplot2::theme_bw() +
  ggplot2::theme(legend.position = "top") +
  ggplot2::labs(
    x = "Debt slope (savings on debt, precision-weighted)",
    y = NULL,
    title = "Co-holding slope: context-adjusted and subgroup estimates"
  )

save_figure(fig_slopes, file.path("output/figures", paste0(stamp, "_context_adjusted_slopes")),
            width = 12, height = 8)

# 7 - console report ----

cat("\n================ CONTEXT HETEROGENEITY CHECKS ================\n")
cat("\n--- Sample composition ---\n"); print(composition)
cat("\n--- Adjusted slopes (debt slope under context fixed effects) ---\n"); print(adjusted_slopes)
cat("\n--- Moderation tests (slope x group interaction, joint F) ---\n"); print(moderation_tests)
cat("\n--- Subgroup slopes (groups with >= 4 studies) ---\n"); print(subgroup_slopes)
cat("\n--- Pooled domain effects by group (RVE) ---\n"); print(domain_effects)
cat("\nFigures and tables written to output/.\n")
