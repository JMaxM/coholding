###
# 01 - Data Preparation
# 260512
###

source("code/functions/coholding_helpers.R")

# 0 - settings ----

ensure_project_dirs()
args <- commandArgs(trailingOnly = TRUE)
input_path <- if (length(args) >= 1) args[[1]] else NULL
input_sheet <- if (length(args) >= 2) args[[2]] else NULL

# 1 - load and prepare data ----

coholding_data <- prepare_coholding_data(path = input_path, sheet = input_sheet)
save_coholding_data(coholding_data)

# 2 - report sample sizes ----

sample_summary <- data.table::data.table(
  sample = c(
    "raw usable debt/savings outcomes",
    "studies with both debt and savings",
    "all debt outcomes",
    "all savings outcomes",
    "increase-only debt outcomes",
    "increase-only savings outcomes",
    "increase-only paired sample"
  ),
  n_studies = c(
    data.table::uniqueN(coholding_data$datafull$study_id),
    length(coholding_data$studies_with_both),
    data.table::uniqueN(coholding_data$data_debt$study_id),
    data.table::uniqueN(coholding_data$data_savings$study_id),
    data.table::uniqueN(coholding_data$debt_increase$study_id),
    data.table::uniqueN(coholding_data$savings_increase$study_id),
    data.table::uniqueN(coholding_data$data_24$study_id)
  ),
  n_effects = c(
    nrow(coholding_data$datafull),
    nrow(coholding_data$data),
    nrow(coholding_data$data_debt),
    nrow(coholding_data$data_savings),
    nrow(coholding_data$debt_increase),
    nrow(coholding_data$savings_increase),
    nrow(coholding_data$data_24)
  )
)

data.table::fwrite(sample_summary, "output/tables/data_prep_sample_summary.csv")

cat("\nPrepared coholding data\n")
cat("Source:", coholding_data$meta$source, "\n")
cat("Sheet:", coholding_data$meta$sheet, "\n")
cat("Saved:", COHOLDING_DATA_OBJECT, "\n\n")
print(sample_summary)
