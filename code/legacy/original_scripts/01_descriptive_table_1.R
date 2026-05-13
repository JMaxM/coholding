# ── Table 1: Descriptive Statistics ──────────────────────────────────────────
summarise_var <- function(x) {
  x <- x[!is.na(x)]
  c(N = length(x), Mean = mean(x), Median = median(x),
    SD = sd(x), Min = min(x), Max = max(x))
}

# Panel A: Study-level
studies <- data %>% group_by(study_id) %>% slice(1)
cat("=== Panel A: Study-Level ===\n")
cat("N studies:", nrow(studies), "\n\n")

cat("Sample size:\n")
print(round(summarise_var(studies$full_sample), 1))

cat("\nIncome distribution (%):\n")
print(round(prop.table(table(studies$country_income)) * 100, 1))

# Panel B: Effect-level
cat("\n=== Panel B: Effect-Level ===\n")
cat("N effects:", nrow(data), "\n\n")

cat("Hedges' g:\n")
print(round(summarise_var(data$yi), 3))

cat("\nStandard error:\n")
print(round(summarise_var(data$Seg), 3))

cat("\nMean age:\n")
print(round(summarise_var(data$age_mean), 1))

cat("\nShare male (%):\n")
print(round(summarise_var(data$gender_m), 1))

cat("\nShare high education (%):\n")
print(round(summarise_var(data$education), 1))

cat("\nOutcome type shares:\n")
cat("Debt outcomes (%):", round(mean(data$savings_outcome == 0, na.rm = TRUE) * 100, 1), "\n")
cat("Savings outcomes (%):", round(mean(data$savings_outcome == 1, na.rm = TRUE) * 100, 1), "\n")