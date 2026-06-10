###
# 02 - Financial Institution Slope Difference Tests
# 260608
###

source("code/functions/coholding_helpers.R")

# 0 - settings ----

ensure_project_dirs()
obj <- load_coholding_data()

fi_results <- build_increase_fi_binary_results(
  obj$dataset,
  debt_outcomes = obj$debt_outcomes,
  savings_outcomes = obj$savings_outcomes
)

# 1 - binary FI slope test ----

binary_regressions <- fi_results$regressions
binary_slope_difference <- fi_results$slope_difference
binary_interaction_model <- fi_results$interaction_model

# 2 - output ----

data.table::fwrite(binary_regressions, "output/tables/fi_binary_regressions.csv")
data.table::fwrite(
  binary_slope_difference,
  "output/tables/fi_binary_slope_difference.csv"
)
data.table::fwrite(
  binary_interaction_model,
  "output/tables/fi_binary_interaction_model.csv"
)

print(binary_regressions)
print(binary_slope_difference)
print(binary_interaction_model)
