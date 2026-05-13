# ---- Outcome lists ----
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

# ---- Helper: prep a subset by outcome names ----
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
    ungroup()
}

# ---- 1) Build domain datasets ----
debt_subset    <- prep_subset(dataset, debt_outcomes)
savings_subset <- prep_subset(dataset, savings_outcomes)

# keep studies observed in BOTH domains (like FE fig)
studies_both <- intersect(unique(debt_subset$study_id), unique(savings_subset$study_id))
debt_subset    <- semi_join(debt_subset,    tibble(study_id = studies_both), by = "study_id")
savings_subset <- semi_join(savings_subset, tibble(study_id = studies_both), by = "study_id")

# ---- 2) Stack outcomes ----
debt3 <- debt_subset    %>% transmute(study_id, effect_id, author_short, outcome = "Debt",    yi, vi)
sav3  <- savings_subset %>% transmute(study_id, effect_id, author_short, outcome = "Savings", yi, vi)
dat3  <- bind_rows(debt3, sav3) %>% mutate(effect_id = as.character(effect_id))
labels3 <- dat3 %>% distinct(study_id, author_short)

# ---- 3) MV-RE: UN *without* within-study random term (primary) ----
fit3 <- rma.mv(
  yi   = dat3$yi,
  V    = dat3$vi,
  mods = ~ outcome - 1,
  random = ~ outcome | study_id,   # <— only between-study layer
  struct = "UN",
  method = "REML",
  data = dat3
)

# (Optional alternatives; use ONE of these instead of the UN line above)
# fit3 <- rma.mv(yi=dat3$yi, V=dat3$vi, mods=~ outcome - 1,
#                random=~ outcome | study_id, struct="DIAG", method="REML", data=dat3)
# fit3 <- rma.mv(yi=dat3$yi, V=dat3$vi, mods=~ outcome - 1,
#                random=~ outcome | study_id, struct="CS",   method="REML", data=dat3)

# ---- 4) Study-level BLUPs -> wide (Debt, Savings) ----
re_all3 <- ranef(fit3)
tab3    <- as.data.frame(re_all3[["~outcome | study_id"]])

re_wide3 <- tibble(
  rowlab = rownames(tab3),
  blup   = tab3$intrcpt
) %>%
  tidyr::separate(rowlab, into = c("outcome","study_id"), sep = "\\|") %>%
  mutate(
    outcome  = stringr::str_trim(outcome),
    study_id = stringr::str_trim(study_id)
  ) %>%
  tidyr::pivot_wider(names_from = outcome, values_from = blup)   # -> Debt, Savings

# ---- 5) Totals (mean + BLUP) + labels ----
mu3 <- coef(fit3)
plot3 <- re_wide3 %>%
  left_join(labels3, by = "study_id") %>%
  mutate(
    debt_total    = Debt    + unname(mu3["outcomeDebt"]),
    savings_total = Savings + unname(mu3["outcomeSavings"])
  )

stopifnot(nrow(plot3) >= 2)

# ---- 6) Plot (same styling; square aspect) ----
L <- max(abs(c(plot3$debt_total, plot3$savings_total)), na.rm = TRUE) + 0.01

p3 <- ggplot(plot3, aes(x = debt_total, y = savings_total)) +
  geom_point(size = 3, color = "#E41A1C") +
  ggrepel::geom_text_repel(aes(label = author_short), size = 3, max.overlaps = Inf, box.padding = 0.5) +
  geom_hline(yintercept = 0, linetype = "dashed", alpha = 0.5) +
  geom_vline(xintercept = 0, linetype = "dashed", alpha = 0.5) +
  geom_smooth(method = "lm", color = "#377EB8", fill = "#377EB8", alpha = 0.2) +
  coord_fixed(ratio = 1, xlim = c(-0.15, 0.15), ylim = c(-0.05, L)) +
  theme_bw() +
  theme(
    axis.text  = element_text(size = 10),
    axis.title = element_text(size = 11)
  ) +
  labs(
    x = "Study-level effect on debt increase outcomes (standardized)",
    y = "Study-level effect on savings increase outcomes (standardized)",
    title = "Study-Level Effects: Debt and Savings Increase Outcomes"
  )

print(p3)
ggsave("fig3_mvRE_totals_debt_vs_savings.png", p3, width = 12, height = 10, dpi = 300)


mv3_fit <- lm(savings_total ~ debt_total, data = plot3)
ci3     <- confint(mv3_fit)["debt_total", ]
r2_3    <- summary(mv3_fit)$r.squared
n_3     <- nrow(plot3)

# Display the OLS regression results
list(
  MVRE3_slope = unname(coef(mv3_fit)["debt_total"]),
  MVRE3_CI    = ci3,
  MVRE3_R2    = r2_3,
  MVRE3_N     = n_3
)

# Print the full regression summary
print(summary(lm(savings_total ~ debt_total, data = plot3)))

# 2) Pooled means (fixed effects) from the MV-RE model
betas3 <- coef(fit3)[c("outcomeDebt","outcomeSavings")]

cat("\nPooled means:\n")
print(betas3)






