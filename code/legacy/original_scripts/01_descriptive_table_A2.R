# ── Table 1 for the actual Figure 2 sample:
#    24 studies with both debt- and savings-increase outcomes,
#    using only those increase-type outcomes ──

summarise_var <- function(x) {
  x <- x[!is.na(x)]
  c(N = length(x), Mean = mean(x), Median = median(x),
    SD = sd(x), Min = min(x), Max = max(x))
}

debt_outcomes <- c(
  "log_take_up_amount","loan_take_up","loan_take_up_amount",
  "debt_amount","log_loan_amount","debt_amount_std","loan_amount",
  "log_debt_amount","other_debt_amount_std","other_debt_amount","debt_rest"
)

savings_outcomes <- c(
  "saves","log_savings_stock","log_savings_flow","savings_stock_total",
  "savings_stock_formal","savings_flow","savings_stock_informal",
  "savings_stock_total_std","savings_rest"
)

debt_increase <- dataset %>%
  filter(outcomesubsub %in% debt_outcomes)

savings_increase <- dataset %>%
  filter(outcomesubsub %in% savings_outcomes)

studies_both_increase <- intersect(
  unique(debt_increase$study_id),
  unique(savings_increase$study_id)
)

# actual Figure 2 sample: only increase-coded outcomes from those 24 studies
data_24 <- dataset %>%
  filter(
    study_id %in% studies_both_increase,
    outcomesubsub %in% c(debt_outcomes, savings_outcomes)
  )

# Panel A: Study-level
studies <- data_24 %>% group_by(study_id) %>% slice(1)
cat("=== Panel A: Study-Level ===\n")
cat("N studies:", nrow(studies), "\n\n")

cat("Sample size:\n")
print(round(summarise_var(studies$full_sample), 1))

cat("\nIncome distribution (%):\n")
print(round(prop.table(table(studies$country_income)) * 100, 1))

# Panel B: Effect-level
cat("\n=== Panel B: Effect-Level ===\n")
cat("N effects:", nrow(data_24), "\n\n")

cat("Hedges' g:\n")
print(round(summarise_var(data_24$yi), 3))

cat("\nStandard error:\n")
print(round(summarise_var(data_24$Seg), 3))

cat("\nMean age:\n")
print(round(summarise_var(data_24$age_mean), 1))

cat("\nShare male (%):\n")
print(round(summarise_var(data_24$gender_m), 1))

cat("\nShare high education (%):\n")
print(round(summarise_var(data_24$education), 1))

cat("\nOutcome type shares:\n")
cat("Debt outcomes (%):", round(mean(data_24$savings_outcome == 0, na.rm = TRUE) * 100, 1), "\n")
cat("Savings outcomes (%):", round(mean(data_24$savings_outcome == 1, na.rm = TRUE) * 100, 1), "\n")

cat("\nIncrease-coded outcome counts:\n")
cat("Debt increase outcomes:", sum(data_24$outcomesubsub %in% debt_outcomes), "\n")
cat("Savings increase outcomes:", sum(data_24$outcomesubsub %in% savings_outcomes), "\n")