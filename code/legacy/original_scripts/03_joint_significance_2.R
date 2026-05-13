###########################################################################
############### Test slope differences via interaction model
###########################################################################

cat("\n========================================\n")
cat("SLOPE DIFFERENCE TESTS (Interaction Model)\n")
cat("========================================\n")

# Assign each study to its FI group
pooled_studies <- pooled_studies %>%
  mutate(
    fi_group = case_when(
      study_id_num %in% bank_only      ~ "Bank",
      study_id_num %in% forprofit_only ~ "For-profit MFI",
      study_id_num %in% mfi_only       ~ "Non-profit MFI",
      TRUE                             ~ "None"
    ),
    fi_group = factor(fi_group, levels = c("None", "Non-profit MFI", "For-profit MFI", "Bank"))
  )

# Interaction model: does slope differ by FI group?
fit_interaction <- lm(
  pooled_effect_savings ~ pooled_effect_debt * fi_group,
  data = pooled_studies,
  weights = precision_weight
)

cat("\n--- Full interaction model ---\n")
print(summary(fit_interaction))

# Joint F-test: are ALL interactions jointly significant?
fit_no_interaction <- lm(
  pooled_effect_savings ~ pooled_effect_debt + fi_group,
  data = pooled_studies,
  weights = precision_weight
)

cat("\n--- F-test: joint significance of slope differences ---\n")
print(anova(fit_no_interaction, fit_interaction))

# Pairwise: is the "None" slope different from the "All studies" slope?
# The "None" slope is the baseline; interactions show how each group shifts it
cat("\n--- Interpretation ---\n")
cat("Baseline slope (None / no FI partner) = coefficient on pooled_effect_debt\n")
cat("Each interaction term shows how much that group's presence ADDS to the slope\n")
cat("If interaction is positive, including that group steepens the slope\n")