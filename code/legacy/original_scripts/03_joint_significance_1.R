###########################################################################
############### Pairwise slope difference tests
###########################################################################

cat("\n========================================\n")
cat("PAIRWISE SLOPE DIFFERENCE TESTS\n")
cat("========================================\n")

# Assign FI group to each study
pooled_studies <- pooled_studies %>%
  mutate(
    fi_group = case_when(
      study_id_num %in% bank_only      ~ "Bank",
      study_id_num %in% forprofit_only ~ "For-profit MFI",
      study_id_num %in% mfi_only       ~ "Non-profit MFI",
      TRUE                             ~ "None"
    )
  )

# All pairwise comparisons between exclusion stages
pairs <- list(
  c("All studies", "Excl. banks"),
  c("All studies", "Excl. all MFIs"),
  c("Excl. banks", "Excl. for-profit MFIs"),
  c("Excl. banks", "Excl. all MFIs"),
  c("Excl. for-profit MFIs", "Excl. all MFIs")
)

for (pair in pairs) {
  df <- all_results %>% filter(subset %in% pair) %>% mutate(group = ifelse(subset == pair[1], 0, 1))
  fit <- lm(pooled_effect_savings ~ pooled_effect_debt * group, data = df, weights = precision_weight)
  
  coefs <- summary(fit)$coefficients
  interaction_row <- coefs["pooled_effect_debt:group", ]
  
  cat(sprintf(
    "\n%s vs %s:\n  Slope diff: %.3f (SE: %.3f), t = %.2f, p = %.4f\n",
    pair[1], pair[2],
    interaction_row["Estimate"],
    interaction_row["Std. Error"],
    interaction_row["t value"],
    interaction_row["Pr(>|t|)"]
  ))
}