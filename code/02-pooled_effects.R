###
# 02 - Pooled Effects
# 260512
###

source("code/functions/coholding_helpers.R")

# 0 - settings ----

ensure_project_dirs()
obj <- load_coholding_data()

# 1 - estimate pooled effects ----

pooled_results <- dplyr::bind_rows(
  fit_domain_fe(obj$data_debt, "All debt"),
  fit_domain_fe(obj$data_savings, "All savings"),
  fit_domain_fe(obj$debt_increase, "Debt increase"),
  fit_domain_fe(obj$savings_increase, "Savings increase"),
  fit_domain_rve(obj$data_debt, "All debt"),
  fit_domain_rve(obj$data_savings, "All savings"),
  fit_domain_rve(obj$debt_increase, "Debt increase"),
  fit_domain_rve(obj$savings_increase, "Savings increase")
)

# 2 - output ----

data.table::fwrite(pooled_results, "output/tables/pooled_effects.csv")

print(pooled_results)
