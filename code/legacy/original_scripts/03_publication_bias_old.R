# Create funnel plots for each domain separately
par(mfrow = c(1, 2))

# Debt funnel plot
funnel(rma(yi = debt_subset$yi, vi = debt_subset$vi), 
       main = "Funnel Plot: Debt Outcomes",
       xlab = "Effect Size (Hedges' g)")

# Savings funnel plot
funnel(rma(yi = savings_subset$yi, vi = savings_subset$vi), 
       main = "Funnel Plot: Savings Outcomes",
       xlab = "Effect Size (Hedges' g)")


# ========================================
# ROBUST BAYESIAN META-ANALYSIS (RoBMA)
# ========================================

# ---- Prepare data ----
# RoBMA needs effect sizes and variances (not standard errors)

debt_data <- debt_subset %>%
  select(yi, vi, author_short) %>%
  filter(is.finite(yi), is.finite(vi), vi > 0)

savings_data <- savings_subset %>%
  select(yi, vi, author_short) %>%
  filter(is.finite(yi), is.finite(vi), vi > 0)

# ---- Fit RoBMA for Debt ----
cat("Fitting RoBMA for debt domain...\n")
robma_debt <- RoBMA(
  d = debt_data$yi,           # Effect sizes
  v = debt_data$vi,           # Variances
  study_names = debt_data$author_short,
  seed = 123,
  parallel = TRUE,            # Use parallel processing for speed
  chains = 4,                 # Number of MCMC chains
  sample = 5000,              # Sampling iterations
  burnin = 2000,              # Burnin iterations
  adapt = 500,                # Adaptation iterations
  thin = 1                    # Thinning
)

cat("Debt domain complete!\n\n")

# ---- Fit RoBMA for Savings ----
cat("Fitting RoBMA for savings domain...\n")
robma_savings <- RoBMA(
  d = savings_data$yi,
  v = savings_data$vi,
  study_names = savings_data$author_short,
  seed = 123,
  parallel = TRUE,
  chains = 4,
  sample = 5000,
  burnin = 2000,
  adapt = 500,
  thin = 1
)

cat("Savings domain complete!\n\n")

# ---- Summaries ----
cat("========================================\n")
cat("DEBT DOMAIN RESULTS\n")
cat("========================================\n")
print(summary(robma_debt))

cat("\n========================================\n")
cat("SAVINGS DOMAIN RESULTS\n")
cat("========================================\n")
print(summary(robma_savings))

# ========================================
# PET-PEESE ANALYSIS
# ========================================

# Simple models
debt_simple <- rma(yi = debt_subset$yi, vi = debt_subset$vi)
savings_simple <- rma(yi = savings_subset$yi, vi = savings_subset$vi)

# Calculate SE
debt_subset$se <- sqrt(debt_subset$vi)
savings_subset$se <- sqrt(savings_subset$vi)

# PET (regress on SE)
pet_debt <- rma(yi = debt_subset$yi, vi = debt_subset$vi, mods = ~ se, method = "FE", data = debt_subset)
pet_savings <- rma(yi = savings_subset$yi, vi = savings_subset$vi, mods = ~ se, method = "FE", data = savings_subset)

# PEESE (regress on variance)
peese_debt <- rma(yi = debt_subset$yi, vi = debt_subset$vi, mods = ~ vi, method = "FE", data = debt_subset)
peese_savings <- rma(yi = savings_subset$yi, vi = savings_subset$vi, mods = ~ vi, method = "FE", data = savings_subset)

# Decision rule
debt_petpeese <- ifelse(pet_debt$pval[1] < 0.05, coef(peese_debt)[1], coef(pet_debt)[1])
savings_petpeese <- ifelse(pet_savings$pval[1] < 0.05, coef(peese_savings)[1], coef(pet_savings)[1])

# Comparison
mu3 <- coef(fit3)

results <- data.frame(
  Method = c("Original pooled", "Original MV-RE", "PET-PEESE"),
  Debt = c(coef(debt_simple), mu3["outcomeDebt"], debt_petpeese),
  Savings = c(coef(savings_simple), mu3["outcomeSavings"], savings_petpeese)
)

print(results)
print(summary(pet_debt))
print(summary(pet_savings))
print(summary(peese_debt))
print(summary(peese_savings))

