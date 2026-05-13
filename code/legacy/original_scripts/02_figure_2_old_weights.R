# --- Outcome lists (unchanged)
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

# --- Helpers
prep_subset <- function(df, outcomes) {
  df %>%
    filter(outcomesubsub %in% outcomes) %>%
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
    mutate(obs_id = paste0(study_id, "_", effect_id))
}

study_fe <- function(df) {
  df2 <- df %>% mutate(factor_study = factor(study_id))
  fit <- rma.mv(
    yi = df2$yi, V = df2$vi,
    mods   = ~ 0 + factor_study,
    random = ~ 1 | obs_id,
    method = "REML", data = df2
  )
  tibble::tibble(
    study_id = str_remove(names(coef(fit)), "^factor_study"),
    pooled   = as.numeric(coef(fit)),
    se       = sqrt(diag(vcov(fit)))
  )
}

# --- Define the 4 exclusion sets
exclusions <- list(
  "All studies"            = c(),
  "Excl. banks"            = c(15, 10, 3),
  "Excl. for-profit MFIs"  = c(15, 10, 3, 25, 6, 19, 34, 13),
  "Excl. all MFIs"         = c(15, 10, 3, 25, 6, 19, 34, 13, 30, 1, 38, 37, 41, 32, 27)
)

# --- Run analysis for each subset
results_list <- list()

for (label in names(exclusions)) {
  exc <- exclusions[[label]]
  
  dat <- dataset %>%
    mutate(study_id = as.numeric(study_id)) %>%
    filter(!study_id %in% exc)
  
  debt_sub    <- prep_subset(dat, debt_outcomes)
  savings_sub <- prep_subset(dat, savings_outcomes)
  
  debt_est    <- study_fe(debt_sub)    %>% rename(pooled_effect_debt = pooled, pooled_se_debt = se)
  savings_est <- study_fe(savings_sub) %>% rename(pooled_effect_savings = pooled, pooled_se_savings = se)
  
  labels_df <- bind_rows(
    debt_sub    %>% select(study_id, author_short),
    savings_sub %>% select(study_id, author_short)
  ) %>% distinct()
  
  merged <- debt_est %>%
    inner_join(savings_est, by = "study_id") %>%
    left_join(labels_df, by = "study_id") %>%
    mutate(
      precision_weight = 1 / (pooled_se_debt^2 + pooled_se_savings^2),
      subset = label
    )
  
  results_list[[label]] <- merged
}

# --- Combine all subsets
all_results <- bind_rows(results_list)
all_results$subset <- factor(all_results$subset, levels = names(exclusions))

# --- Use full set for points
pooled_studies <- results_list[["All studies"]]

# --- Assign each study to the exclusion stage where it gets dropped
bank_only      <- c(15, 10, 3)
forprofit_only <- setdiff(c(15, 10, 3, 25, 6, 19, 34, 13), bank_only)
mfi_only       <- setdiff(c(15, 10, 3, 25, 6, 19, 34, 13, 30, 1, 38, 37, 41, 32, 27),
                          c(15, 10, 3, 25, 6, 19, 34, 13))

pooled_studies <- pooled_studies %>%
  mutate(
    study_id_num = as.numeric(study_id),
    dot_group = case_when(
      study_id_num %in% bank_only       ~ "Dropped: banks",
      study_id_num %in% forprofit_only  ~ "Dropped: for-profit MFIs",
      study_id_num %in% mfi_only        ~ "Dropped: non-profit MFIs",
      TRUE                              ~ "Retained (no FI partner)"
    ),
    dot_group = factor(dot_group, levels = c(
      "Retained (no FI partner)",
      "Dropped: non-profit MFIs",
      "Dropped: for-profit MFIs",
      "Dropped: banks"
    ))
  )

# --- Axis limits: trim left side a bit, do not force symmetry
x_vals <- pooled_studies$pooled_effect_debt
y_vals <- pooled_studies$pooled_effect_savings

x_pad <- 0.03
y_pad <- 0.02

min_val_x <- min(x_vals, na.rm = TRUE) - x_pad
max_val_x <- max(x_vals, na.rm = TRUE) + x_pad
min_val_y <- min(y_vals, na.rm = TRUE) - y_pad
max_val_y <- max(y_vals, na.rm = TRUE) + y_pad


# --- Colors: regression lines in blue shades
line_colors <- c(
  "All studies"            = "#08306B",
  "Excl. banks"            = "#2171B5",
  "Excl. for-profit MFIs"  = "#4292C6",
  "Excl. all MFIs"         = "#9ECAE1"
)



# --- Dots: all red, different shapes per exclusion stage
dot_shapes <- c(
  "Retained (no FI partner)"  = 16,
  "Dropped: non-profit MFIs"  = 17,
  "Dropped: for-profit MFIs"  = 15,
  "Dropped: banks"            = 18
)

# --- Summaries for each regression line
reg_summary <- purrr::map_dfr(names(results_list), function(label) {
  df <- results_list[[label]]
  fit <- lm(pooled_effect_savings ~ pooled_effect_debt, data = df, weights = precision_weight)
  
  tibble(
    subset = label,
    slope = unname(coef(fit)["pooled_effect_debt"]),
    intercept = unname(coef(fit)["(Intercept)"])
  )
}) %>%
  mutate(
    subset = factor(subset, levels = names(exclusions))
  )

# --- Put slope labels near the lines (slightly offset to avoid overlap)
label_x_positions <- c(
  "All studies"           = 0.28,
  "Excl. banks"           = 0.21,
  "Excl. for-profit MFIs" = 0.15,
  "Excl. all MFIs"        = 0.08
)

label_y_nudge <- c(
  "All studies"           = 0.019,
  "Excl. banks"           = 0.02,
  "Excl. for-profit MFIs" = 0.013,
  "Excl. all MFIs"        = -0.020
)

reg_summary <- reg_summary %>%
  mutate(
    x = unname(label_x_positions[as.character(subset)]),
    y = intercept + slope * x + unname(label_y_nudge[as.character(subset)]),
    label_text = sprintf("slope = %.2f", slope)
  )

# --- Plot
p <- ggplot() +
  geom_point(
    data = pooled_studies,
    aes(
      x = pooled_effect_debt,
      y = pooled_effect_savings,
      size = precision_weight,
      shape = dot_group
    ),
    color = "#E41A1C",
    alpha = 0.8
  ) +
  scale_size_continuous(range = c(2, 7), guide = "none") +
  scale_shape_manual(values = dot_shapes, name = "Study type") +
  
  # Regression lines without confidence intervals
  geom_smooth(
    data = all_results,
    aes(
      x = pooled_effect_debt,
      y = pooled_effect_savings,
      weight = precision_weight,
      color = subset
    ),
    method = "lm",
    se = FALSE,
    linewidth = 1
  ) +
  
  # Slope labels placed near the lines
  geom_text(
    data = reg_summary,
    aes(x = x, y = y, label = label_text, color = subset),
    size = 3.3,
    show.legend = FALSE
  ) +
  
  scale_color_manual(values = line_colors, name = "Regression") +
  geom_hline(yintercept = 0, linetype = "dashed", alpha = 0.5) +
  geom_vline(xintercept = 0, linetype = "dashed", alpha = 0.5) +
  coord_fixed(
    ratio = 1,
    xlim = c(min_val_x, max_val_x),
    ylim = c(min_val_y, max_val_y)
  ) +
  theme_bw() +
  theme(
    axis.text    = element_text(size = 10),
    axis.title   = element_text(size = 11),
    legend.title = element_text(size = 10),
    legend.text  = element_text(size = 9)
  ) +
  guides(
    shape = guide_legend(override.aes = list(size = 4), position = "right"),
    color = guide_legend(position = "bottom")
  ) +
  labs(
    x = "Study-level effect on debt increase outcomes (standardized)",
    y = "Study-level effect on savings increase outcomes (standardized)",
    title = "Study-Level Effects: Debt and Savings Increase Outcomes"
  )

print(p)
ggsave("debt_savings_correlation_multilevel.png", plot = p, width = 12, height = 10, dpi = 300)

###########################################################################
############### get outputs for results section
###########################################################################

cat("\n========================================\n")
cat("REGRESSION RESULTS BY SUBSET\n")
cat("========================================\n")

for (label in names(exclusions)) {
  df <- results_list[[label]]
  fit <- lm(pooled_effect_savings ~ pooled_effect_debt, data = df, weights = precision_weight)
  slope <- unname(coef(fit)["pooled_effect_debt"])
  pval  <- summary(fit)$coefficients["pooled_effect_debt", "Pr(>|t|)"]
  ci    <- confint(fit)["pooled_effect_debt", ]
  r2    <- summary(fit)$r.squared
  n     <- nrow(df)
  
  cat(sprintf(
    "\n%s (N = %d):\n  Slope: %.3f (95%% CI [%.3f, %.3f]), p = %.4f, R² = %.3f\n  Significant at 5%%: %s\n",
    label, n, slope, ci[1], ci[2], pval, r2, ifelse(pval < 0.05, "YES", "NO")
  ))
}

# --- For comparison: unweighted OLS on full sample
cat("\n--- Unweighted OLS (full sample, for comparison) ---\n")
fe_fit_uw <- lm(pooled_effect_savings ~ pooled_effect_debt, data = pooled_studies)
print(summary(fe_fit_uw))