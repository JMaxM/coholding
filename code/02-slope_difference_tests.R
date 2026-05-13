###
# 02 - Financial Institution Slope Difference Tests
# 260512
###

source("code/functions/coholding_helpers.R")

# 0 - settings ----

ensure_project_dirs()
obj <- load_coholding_data()
subset_results <- build_increase_subset_results(
  obj$dataset,
  debt_outcomes = obj$debt_outcomes,
  savings_outcomes = obj$savings_outcomes
)

all_results <- subset_results$all_results
pooled_studies <- subset_results$pooled_studies

# 1 - pairwise exclusion-stage slope tests ----

pairs <- list(
  c("All studies", "Excl. banks"),
  c("All studies", "Excl. all FI partners"),
  c("Excl. banks", "Excl. for-profit MFIs"),
  c("Excl. banks", "Excl. all FI partners"),
  c("Excl. for-profit MFIs", "Excl. all FI partners")
)

pairwise_tests <- purrr::map_dfr(pairs, function(pair) {
  df <- all_results |>
    dplyr::filter(subset %in% pair) |>
    dplyr::mutate(group = ifelse(subset == pair[[1]], 0, 1))

  fit <- stats::lm(
    pooled_effect_savings ~ pooled_effect_debt * group,
    data = df,
    weights = precision_weight
  )
  interaction <- summary(fit)$coefficients["pooled_effect_debt:group", ]

  tibble::tibble(
    comparison = paste(pair, collapse = " vs "),
    slope_difference = interaction[["Estimate"]],
    se = interaction[["Std. Error"]],
    t_value = interaction[["t value"]],
    p_value = interaction[["Pr(>|t|)"]]
  )
})

# 2 - interaction model by FI group ----

pooled_studies <- pooled_studies |>
  dplyr::mutate(
    fi_group = dplyr::case_when(
      study_id_num %in% FI_GROUPS$banks ~ "Bank",
      study_id_num %in% FI_GROUPS$for_profit_mfis ~ "For-profit MFI",
      study_id_num %in% FI_GROUPS$non_profit_mfis ~ "Non-profit MFI",
      TRUE ~ "None"
    ),
    fi_group = factor(fi_group, levels = c("None", "Non-profit MFI", "For-profit MFI", "Bank"))
  )

fit_interaction <- stats::lm(
  pooled_effect_savings ~ pooled_effect_debt * fi_group,
  data = pooled_studies,
  weights = precision_weight
)

fit_no_interaction <- stats::lm(
  pooled_effect_savings ~ pooled_effect_debt + fi_group,
  data = pooled_studies,
  weights = precision_weight
)

joint_test <- stats::anova(fit_no_interaction, fit_interaction)

interaction_results <- broom::tidy(fit_interaction)
joint_test_results <- broom::tidy(joint_test)

# 3 - output ----

data.table::fwrite(pairwise_tests, "output/tables/fi_slope_pairwise_tests.csv")
data.table::fwrite(interaction_results, "output/tables/fi_slope_interaction_model.csv")
data.table::fwrite(joint_test_results, "output/tables/fi_slope_joint_test.csv")

print(pairwise_tests)
print(interaction_results)
print(joint_test_results)
