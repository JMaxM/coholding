# data_debt, data_savings must have: yi, vi, study_id, author_short
prep <- function(df) {
  df %>%
    mutate(
      study_id     = as.character(study_id),
      author_short = as.character(author_short),
      yi = as.numeric(yi),
      vi = as.numeric(vi)
    ) %>%
    filter(is.finite(yi), is.finite(vi), vi > 0) %>%
    group_by(study_id) %>%
    mutate(effect_id = row_number()) %>%
    ungroup() %>%
    # Unique row-level ID for within-study heterogeneity
    mutate(obs_id = paste0(study_id, "_", effect_id))
}

study_fe <- function(df) {
  df2 <- prep(df) %>%
    mutate(factor_study = factor(study_id))
  fit <- rma.mv(
    yi = df2$yi, V = df2$vi,
    mods = ~ 0 + factor_study,
    # FIX: only within-study layer; between-study variation
    # is absorbed by study fixed effects
    random = ~ 1 | obs_id,
    method = "REML", data = df2
  )
  tibble(
    study_id = str_remove(names(coef(fit)), "^factor_study"),
    pooled   = as.numeric(coef(fit)),
    se       = sqrt(diag(vcov(fit)))
  )
}

debt    <- study_fe(data_debt)    %>% rename(pooled_debt = pooled,   se_debt = se)
savings <- study_fe(data_savings) %>% rename(pooled_savings = pooled, se_savings = se)

labels <- bind_rows(
  prep(data_debt)    %>% select(study_id, author_short),
  prep(data_savings) %>% select(study_id, author_short)
) %>% distinct()

plot_df <- debt %>%
  inner_join(savings, by = "study_id") %>%
  left_join(labels,  by = "study_id") %>%
  # Precision weight: inverse of combined variance across both axes
  mutate(precision_weight = 1 / (se_debt^2 + se_savings^2))

stopifnot(nrow(plot_df) >= 2)

max_abs_x <- max(abs(plot_df$pooled_debt), na.rm = TRUE)
y_min <- min(plot_df$pooled_savings, na.rm = TRUE) - 0.01
y_max <- max(plot_df$pooled_savings, na.rm = TRUE) + 0.01

p <- ggplot(plot_df, aes(x = pooled_debt, y = pooled_savings)) +
  geom_point(aes(size = precision_weight), color = "#E41A1C", alpha = 0.8) +
  scale_size_continuous(range = c(1.5, 6), guide = "none") +
  geom_text_repel(aes(label = author_short), size = 3, max.overlaps = Inf, box.padding = 0.5) +
  geom_hline(yintercept = 0, linetype = "dashed", alpha = 0.5) +
  geom_vline(xintercept = 0, linetype = "dashed", alpha = 0.5) +
  geom_smooth(aes(weight = precision_weight), method = "lm",
              color = "#377EB8", fill = "#377EB8", alpha = 0.2) +
  coord_fixed(ratio = 1, xlim = c(-max_abs_x, max_abs_x), ylim = c(y_min, y_max)) +
  theme_bw() +
  theme(
    axis.text  = element_text(size = 10),
    axis.title = element_text(size = 11)
  ) +
  labs(
    x = "Study-level effect on debt outcomes (standardized)",
    y = "Study-level effect on savings outcomes (standardized)",
    title = "Study-Level Effects: All Debt and Savings Outcomes (Fixed Effects)"
  )

print(p)
ggsave("fig2_studyFE_debt_vs_savings.png", p, width = 12, height = 10, dpi = 300)

###########################################################################
###############get outputs for results section
###########################################################################

# Weighted OLS
fe_fit <- lm(pooled_savings ~ pooled_debt, data = plot_df, weights = precision_weight)
ci     <- confint(fe_fit)["pooled_debt", ]
r2     <- summary(fe_fit)$r.squared
n_stud <- nrow(plot_df)

cat("\n--- Weighted OLS ---\n")
print(summary(fe_fit))

list(slope = unname(coef(fe_fit)["pooled_debt"]),
     ci_lo = ci[1], ci_hi = ci[2], R2 = r2, N = n_stud)

# Unweighted OLS for comparison
cat("\n--- Unweighted OLS (for comparison) ---\n")
fe_fit_uw <- lm(pooled_savings ~ pooled_debt, data = plot_df)
print(summary(fe_fit_uw))





# --- Summary output for results section ---
slope <- unname(coef(fe_fit)["pooled_debt"])
pval  <- summary(fe_fit)$coefficients["pooled_debt", "Pr(>|t|)"]
ci    <- confint(fe_fit)["pooled_debt", ]

cat(sprintf(
  "\nSlope: %.3f (95%% CI [%.3f, %.3f]), p = %.3f, N = %d, R² = %.3f\n",
  slope, ci[1], ci[2], pval, nrow(plot_df), summary(fe_fit)$r.squared
))
cat(sprintf("Significant at 5%%: %s\n", ifelse(pval < 0.05, "YES", "NO")))





