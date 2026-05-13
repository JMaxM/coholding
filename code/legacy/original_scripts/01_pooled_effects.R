
rma.uni(yi = yi, vi = vi, method = "FE", data = data_debt)
rma.uni(yi = yi, vi = vi, method = "FE", data = data_savings)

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

# keep only studies that appear in both increase domains
common_studies <- intersect(unique(debt_increase$study_id),
                            unique(savings_increase$study_id))

debt_increase <- debt_increase %>%
  filter(study_id %in% common_studies)

savings_increase <- savings_increase %>%
  filter(study_id %in% common_studies)

rma.uni(yi = yi, vi = vi, method = "FE", data = debt_increase)
rma.uni(yi = yi, vi = vi, method = "FE", data = savings_increase)



rma.uni(yi = yi, vi = vi, method = "FE", data = data_debt)
rma.uni(yi = yi, vi = vi, method = "FE", data = data_savings)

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

# keep only studies that appear in both increase domains
common_studies <- intersect(unique(debt_increase$study_id),
                            unique(savings_increase$study_id))

debt_increase <- debt_increase %>%
  filter(study_id %in% common_studies)

savings_increase <- savings_increase %>%
  filter(study_id %in% common_studies)

rma.uni(yi = yi, vi = vi, method = "FE", data = debt_increase)
rma.uni(yi = yi, vi = vi, method = "FE", data = savings_increase)



rve_eff <- function(data, study_id_var = "study_id", yi_var = "yi", vi_var = "vi") {
  robu(
    formula = as.formula(paste(yi_var, "~ 1")),
    data = data,
    studynum = data[[study_id_var]],
    var.eff.size = data[[vi_var]]
  )
}


# --- RVE results
rve_eff(data_debt)
rve_eff(data_savings)
rve_eff(debt_increase)
rve_eff(savings_increase)
