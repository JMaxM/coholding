###
# 02 - Descriptive Statistics
# 260512
###

source("code/functions/coholding_helpers.R")

# 0 - settings ----

ensure_project_dirs()
obj <- load_coholding_data()

make_descriptives <- function(dt, label) {
  studies <- data.table::as.data.table(dt)[, .SD[1], by = study_id]

  rows <- list(
    data.table::data.table(sample = label, panel = "Study", variable = "Studies", statistic = "N", value = data.table::uniqueN(dt$study_id)),
    data.table::data.table(sample = label, panel = "Study", variable = "Sample size", statistic = names(summarise_var(studies$full_sample)), value = as.numeric(summarise_var(studies$full_sample))),
    data.table::data.table(sample = label, panel = "Effect", variable = "Effects", statistic = "N", value = nrow(dt)),
    data.table::data.table(sample = label, panel = "Effect", variable = "Hedges g", statistic = names(summarise_var(dt$yi)), value = as.numeric(summarise_var(dt$yi))),
    data.table::data.table(sample = label, panel = "Effect", variable = "Standard error", statistic = names(summarise_var(dt$Seg)), value = as.numeric(summarise_var(dt$Seg))),
    data.table::data.table(sample = label, panel = "Sample", variable = "Mean age", statistic = names(summarise_var(dt$age_mean)), value = as.numeric(summarise_var(dt$age_mean))),
    data.table::data.table(sample = label, panel = "Sample", variable = "Share male", statistic = names(summarise_var(dt$gender_m)), value = as.numeric(summarise_var(dt$gender_m))),
    data.table::data.table(sample = label, panel = "Sample", variable = "Education above primary", statistic = names(summarise_var(dt$education)), value = as.numeric(summarise_var(dt$education)))
  )

  if ("country_income" %in% names(studies)) {
    income <- studies[, .N, by = country_income][
      , value := 100 * N / sum(N)
    ][
      , .(
        sample = label,
        panel = "Study",
        variable = paste0("Country income: ", country_income),
        statistic = "Percent",
        value = value
      )
    ]
    rows <- c(rows, list(income))
  }

  outcome_shares <- data.table::as.data.table(dt)[
    , .(
      debt = mean(savings_outcome == 0, na.rm = TRUE) * 100,
      savings = mean(savings_outcome == 1, na.rm = TRUE) * 100
    )
  ] |>
    tidyr::pivot_longer(cols = c("debt", "savings"), names_to = "domain", values_to = "value") |>
    dplyr::transmute(
      sample = label,
      panel = "Effect",
      variable = paste0(stringr::str_to_title(domain), " outcomes"),
      statistic = "Percent",
      value = value
    ) |>
    data.table::as.data.table()

  data.table::rbindlist(c(rows, list(outcome_shares)), fill = TRUE)
}

# 1 - create tables ----

descriptives <- data.table::rbindlist(list(
  make_descriptives(obj$data, "Table 1: all debt and savings outcomes"),
  make_descriptives(obj$data_24, "Table A2: debt and savings increase outcomes")
), fill = TRUE)

data.table::fwrite(descriptives, "output/tables/descriptive_statistics.csv")

print(descriptives)
