###
# 02 - PET-PEESE Publication Bias Checks
# 260512
###

source("code/functions/coholding_helpers.R")

# 0 - settings ----

ensure_project_dirs()
obj <- load_coholding_data()

fit_pet <- function(df, outcome_name) {
  df <- df |>
    dplyr::mutate(sei = sqrt(vi))
  mod <- robumeta::robu(
    formula = yi ~ sei,
    data = df,
    studynum = df$study_id,
    var.eff.size = df$vi,
    small = TRUE
  )
  est <- mod$reg_table$b.r[1]
  se <- mod$reg_table$SE[1]
  tcrit <- stats::qt(0.975, df = mod$reg_table$dfs[1])

  tibble::tibble(
    outcome = outcome_name,
    method = "PET",
    estimate = est,
    se = se,
    ci_lb = est - tcrit * se,
    ci_ub = est + tcrit * se,
    degrees_freedom = mod$reg_table$dfs[1]
  )
}

fit_peese <- function(df, outcome_name) {
  mod <- robumeta::robu(
    formula = yi ~ vi,
    data = df,
    studynum = df$study_id,
    var.eff.size = df$vi,
    small = TRUE
  )
  est <- mod$reg_table$b.r[1]
  se <- mod$reg_table$SE[1]
  tcrit <- stats::qt(0.975, df = mod$reg_table$dfs[1])

  tibble::tibble(
    outcome = outcome_name,
    method = "PEESE",
    estimate = est,
    se = se,
    ci_lb = est - tcrit * se,
    ci_ub = est + tcrit * se,
    degrees_freedom = mod$reg_table$dfs[1]
  )
}

# 1 - estimate checks ----

publication_bias_results <- dplyr::bind_rows(
  fit_domain_rve(obj$data_debt, "All debt"),
  fit_domain_rve(obj$data_savings, "All savings"),
  fit_domain_rve(obj$debt_increase, "Debt increase"),
  fit_domain_rve(obj$savings_increase, "Savings increase"),
  fit_pet(obj$data_debt, "All debt"),
  fit_pet(obj$data_savings, "All savings"),
  fit_pet(obj$debt_increase, "Debt increase"),
  fit_pet(obj$savings_increase, "Savings increase"),
  fit_peese(obj$data_debt, "All debt"),
  fit_peese(obj$data_savings, "All savings"),
  fit_peese(obj$debt_increase, "Debt increase"),
  fit_peese(obj$savings_increase, "Savings increase")
) |>
  dplyr::arrange(outcome, method)

# 2 - output ----

data.table::fwrite(publication_bias_results, "output/tables/publication_bias_pet_peese.csv")

print(publication_bias_results, n = Inf)
