# --- Helper functions ---
rve_eff <- function(data, study_id_var = "study_id", yi_var = "yi", vi_var = "vi") {
  robu(
    formula = as.formula(paste(yi_var, "~ 1")),
    data = data,
    studynum = data[[study_id_var]],
    var.eff.size = data[[vi_var]]
  )
}

fit_domain_rve <- function(df) {
  mod   <- rve_eff(df)
  est   <- as.numeric(mod$reg_table$b.r[1])
  se    <- as.numeric(mod$reg_table$SE[1])
  tcrit <- qt(0.975, df = as.numeric(mod$reg_table$dfs[1]))
  tibble(estimate = est, se = se, ci_lb = est - tcrit * se, ci_ub = est + tcrit * se)
}

fit_pet <- function(df, outcome_name) {
  df    <- df %>% mutate(sei = sqrt(vi))
  mod   <- robu(formula = yi ~ sei, data = df, studynum = study_id, var.eff.size = vi, small = TRUE)
  est   <- mod$reg_table$b.r[1]
  se    <- mod$reg_table$SE[1]
  tcrit <- qt(0.975, df = mod$reg_table$dfs[1])
  tibble(Outcome = outcome_name, Method = "PET",
         Estimate = est, SE = se,
         CI_L = est - tcrit * se, CI_U = est + tcrit * se)
}

fit_peese <- function(df, outcome_name) {
  mod   <- robu(formula = yi ~ vi, data = df, studynum = study_id, var.eff.size = vi, small = TRUE)
  est   <- mod$reg_table$b.r[1]
  se    <- mod$reg_table$SE[1]
  tcrit <- qt(0.975, df = mod$reg_table$dfs[1])
  tibble(Outcome = outcome_name, Method = "PEESE",
         Estimate = est, SE = se,
         CI_L = est - tcrit * se, CI_U = est + tcrit * se)
}

# --- RVE (Unadjusted) ---
res_rve <- bind_rows(
  fit_domain_rve(data_debt)        %>% transmute(Outcome = "All debt",         Method = "RVE (Unadjusted)", Estimate = estimate, SE = se, CI_L = ci_lb, CI_U = ci_ub),
  fit_domain_rve(data_savings)     %>% transmute(Outcome = "All savings",      Method = "RVE (Unadjusted)", Estimate = estimate, SE = se, CI_L = ci_lb, CI_U = ci_ub),
  fit_domain_rve(debt_increase)    %>% transmute(Outcome = "Debt increase",    Method = "RVE (Unadjusted)", Estimate = estimate, SE = se, CI_L = ci_lb, CI_U = ci_ub),
  fit_domain_rve(savings_increase) %>% transmute(Outcome = "Savings increase", Method = "RVE (Unadjusted)", Estimate = estimate, SE = se, CI_L = ci_lb, CI_U = ci_ub)
)

# --- PET ---
res_pet <- bind_rows(
  fit_pet(data_debt,        "All debt"),
  fit_pet(data_savings,     "All savings"),
  fit_pet(debt_increase,    "Debt increase"),
  fit_pet(savings_increase, "Savings increase")
)

# --- PEESE ---
res_peese <- bind_rows(
  fit_peese(data_debt,        "All debt"),
  fit_peese(data_savings,     "All savings"),
  fit_peese(debt_increase,    "Debt increase"),
  fit_peese(savings_increase, "Savings increase")
)

# --- Combine and print ---
results <- bind_rows(res_rve, res_pet, res_peese) %>%
  arrange(Outcome, Method)

print(results, n = Inf)