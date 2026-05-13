# --- Prep (unchanged) ---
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
    ungroup()
}

debt <- prep(data_debt)    %>% transmute(study_id, effect_id, author_short, outcome = "Debt",    yi, vi)
sav  <- prep(data_savings) %>% transmute(study_id, effect_id, author_short, outcome = "Savings", yi, vi)
dat  <- bind_rows(debt, sav) %>% mutate(effect_id = as.character(effect_id))
labels <- dat %>% distinct(study_id, author_short)

# --- MV-RE: UN *without* within-study random term (primary) ---
fit_mv <- rma.mv(
  yi   = dat$yi,
  V    = dat$vi,
  mods = ~ outcome - 1,
  random = ~ outcome | study_id,   # <— only between-study layer
  struct = "UN",
  method = "REML",
  data = dat
)

# (Optional alternatives; pick ONE if you want to refit)
# fit_mv <- rma.mv(yi=dat$yi, V=dat$vi, mods=~ outcome - 1,
#                  random=~ outcome | study_id, struct="DIAG", method="REML", data=dat)
# fit_mv <- rma.mv(yi=dat$yi, V=dat$vi, mods=~ outcome - 1,
#                  random=~ outcome | study_id, struct="CS",   method="REML", data=dat)

# --- BLUPs (study-level) -> wide (Debt, Savings) ---
re_all <- ranef(fit_mv)
tab    <- as.data.frame(re_all[["~outcome | study_id"]])

re_wide <- tibble(
  rowlab = rownames(tab),
  blup   = tab$intrcpt
) %>%
  tidyr::separate(rowlab, into = c("outcome","study_id"), sep = "\\|") %>%
  mutate(
    outcome  = stringr::str_trim(outcome),
    study_id = stringr::str_trim(study_id)
  ) %>%
  tidyr::pivot_wider(names_from = outcome, values_from = blup)   # -> Debt, Savings

# --- Add pooled means to get totals (mean + BLUP) + labels ---
mu <- coef(fit_mv)
plot_df <- re_wide %>%
  left_join(labels, by = "study_id") %>%
  mutate(
    debt_total    = Debt    + unname(mu["outcomeDebt"]),
    savings_total = Savings + unname(mu["outcomeSavings"])
  )

# --- Plot (same look as before; totals = mean + BLUP) ---
L <- max(abs(c(plot_df$debt_total, plot_df$savings_total)), na.rm = TRUE) + 0.01
p_mv <- ggplot(plot_df, aes(debt_total, savings_total)) +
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
    x = "Study-level effect on debt outcomes (standardized)",
    y = "Study-level effect on savings outcomes (standardized)",
    title = "Study-Level Effects: All Debt and Savings Outcomes"
  )
print(p_mv)



mv_fit   <- lm(savings_total ~ debt_total, data = plot_df)
mv_slope <- unname(coef(mv_fit)["debt_total"])     
mv_ci    <- confint(mv_fit)["debt_total", ]        # 95% CI for the plotted slope
mv_R2    <- summary(mv_fit)$r.squared
mv_N     <- nrow(plot_df)

# Display the OLS regression results
list(
  MVRE_slope = mv_slope, 
  MVRE_CI = mv_ci, 
  MVRE_R2 = mv_R2, 
  MVRE_N = mv_N
)


