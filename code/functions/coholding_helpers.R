###
# Shared Helpers For Coholding Analyses
# 260512
###

if (!requireNamespace("pacman", quietly = TRUE)) {
  install.packages("pacman")
}

pacman::p_load(
  data.table,
  readxl,
  metafor,
  robumeta,
  ggplot2,
  ggrepel,
  dplyr,
  tidyr,
  stringr,
  purrr,
  tibble,
  scales
)

COHOLDING_DATA_OBJECT <- "temp/coholding_data.rds"

COHOLDING_DEBT_OUTCOMES <- c(
  "log_take_up_amount",
  "loan_take_up",
  "loan_take_up_amount",
  "debt_amount",
  "log_loan_amount",
  "debt_amount_std",
  "loan_amount",
  "log_debt_amount",
  "other_debt_amount_std",
  "other_debt_amount",
  "debt_rest"
)

COHOLDING_SAVINGS_OUTCOMES <- c(
  "saves",
  "log_savings_stock",
  "log_savings_flow",
  "savings_stock_total",
  "savings_stock_formal",
  "savings_flow",
  "savings_stock_informal",
  "savings_stock_total_std",
  "savings_rest"
)

COHOLDING_DEBT_OUTCOMES_FALLBACK <- unique(c(
  COHOLDING_DEBT_OUTCOMES,
  "borrowing_flow",
  "borrowing_stock",
  "borrowing_rest",
  "has_loan",
  "loan_instances",
  "loan_takeup"
))

COHOLDING_SAVINGS_OUTCOMES_FALLBACK <- unique(c(
  COHOLDING_SAVINGS_OUTCOMES,
  "has_savings",
  "savings_increase",
  "savings_stock",
  "formal_stock",
  "formal_flow",
  "formal_yes",
  "informal_stock",
  "informal_increase",
  "informal_yes"
))

FI_EXCLUSIONS <- list(
  "All studies" = c(),
  "Excl. banks" = c(15, 10, 3),
  "Excl. for-profit MFIs" = c(15, 10, 3, 25, 6, 19, 34, 13),
  "Excl. all FI partners" = c(15, 10, 3, 25, 6, 19, 34, 13, 30, 1, 38, 37, 41, 32, 27)
)

FI_GROUPS <- list(
  banks = c(15, 10, 3),
  for_profit_mfis = c(25, 6, 19, 34, 13),
  non_profit_mfis = c(30, 1, 38, 37, 41, 32, 27)
)

FI_BINARY_LEVELS <- c("No FI partner", "Any FI partner")

ensure_project_dirs <- function() {
  dirs <- c(
    "input",
    "temp",
    "output",
    "output/figures",
    "output/tables",
    "paper/drafts",
    "paper/figures",
    "paper/tables",
    "dev-notes",
    "literature"
  )
  invisible(lapply(dirs, dir.create, recursive = TRUE, showWarnings = FALSE))
}

find_input_file <- function(path = NULL) {
  if (!is.null(path) && nzchar(path)) {
    if (file.exists(path)) {
      return(normalizePath(path, winslash = "/", mustWork = TRUE))
    }
    stop("Requested input file does not exist: ", path, call. = FALSE)
  }

  candidates <- c(
    "input/MetaAnalysis_dataset_251015.xlsx",
    "input/260204_MetaAnalysis_dataset_2.0.xlsx",
    "data/MetaAnalysis_dataset_251015.xlsx",
    "../economic-effects-fin-ed-meta/input/260204_MetaAnalysis_dataset_2.0.xlsx"
  )

  existing <- candidates[file.exists(candidates)]
  if (length(existing) == 0) {
    stop(
      "No input Excel file found. Put the coholding dataset in input/ ",
      "or pass the path as the first argument to code/01-data_prep.R.",
      call. = FALSE
    )
  }

  normalizePath(existing[[1]], winslash = "/", mustWork = TRUE)
}

choose_excel_sheet <- function(path, sheet = NULL) {
  sheets <- readxl::excel_sheets(path)
  if (!is.null(sheet) && sheet %in% sheets) {
    return(sheet)
  }
  if ("Data" %in% sheets) {
    return("Data")
  }
  if ("Full" %in% sheets) {
    return("Full")
  }
  sheets[[1]]
}

derive_outcome_column <- function(dt) {
  if ("outcomesubsub" %in% names(dt)) {
    return("outcomesubsub")
  }
  if ("outcome" %in% names(dt)) {
    dt[, outcomesubsub := as.character(outcome)]
    return("outcomesubsub")
  }
  stop("Expected either `outcomesubsub` or `outcome` in the input data.", call. = FALSE)
}

derive_savings_outcome <- function(dt, outcome_col) {
  if ("savings_outcome" %in% names(dt)) {
    dt[savings_outcome == "x", savings_outcome := NA]
    dt[, savings_outcome := as.numeric(savings_outcome)]
    return(dt)
  }

  outcome <- tolower(as.character(dt[[outcome_col]]))
  savings_pattern <- "saving|saves|formal|informal|pension"
  debt_pattern <- "borrow|loan|debt|credit|arrears|repay|delinq|default"

  dt[, savings_outcome := dplyr::case_when(
    stringr::str_detect(outcome, savings_pattern) ~ 1,
    stringr::str_detect(outcome, debt_pattern) ~ 0,
    TRUE ~ NA_real_
  )]

  dt
}

select_increase_outcomes <- function(outcome_source = "outcomesubsub") {
  if (identical(outcome_source, "outcome")) {
    return(list(
      debt = COHOLDING_DEBT_OUTCOMES_FALLBACK,
      savings = COHOLDING_SAVINGS_OUTCOMES_FALLBACK
    ))
  }

  list(
    debt = COHOLDING_DEBT_OUTCOMES,
    savings = COHOLDING_SAVINGS_OUTCOMES
  )
}

normalise_column_types <- function(dt) {
  factor_vars <- c(
    "author",
    "author_short",
    "country",
    "country_income",
    "year",
    "delivery",
    "instructor",
    "collection",
    "subgroup",
    "group",
    "format",
    "focus_tag"
  )

  numeric_vars <- c(
    "study_id",
    "budgeting",
    "saving",
    "credit",
    "products",
    "insurance",
    "interactive",
    "roleplaying",
    "oneonone",
    "nudges",
    "edutainment",
    "n_sessions",
    "hours_pS",
    "total_time",
    "time_span",
    "finlit",
    "selfcontrol",
    "discount",
    "tech",
    "age_mean",
    "entrepreneurs",
    "education",
    "f_lit_high",
    "gender_m",
    "clustered",
    "attrition",
    "measure_time",
    "cost",
    "n_t",
    "n_c",
    "sample",
    "full_sample",
    "savings_outcome",
    "unclear",
    "adjusted",
    "control_mean",
    "regression_c",
    "SE",
    "sei",
    "Seg",
    "inverseSEg",
    "yi",
    "lb",
    "ub",
    "vi"
  )

  for (col in intersect(factor_vars, names(dt))) {
    dt[, (col) := as.factor(get(col))]
  }

  for (col in intersect(numeric_vars, names(dt))) {
    dt[, (col) := suppressWarnings(as.numeric(get(col)))]
  }

  dt
}

read_coholding_raw <- function(path = NULL, sheet = NULL) {
  input_path <- find_input_file(path)
  input_sheet <- choose_excel_sheet(input_path, sheet)

  dt <- readxl::read_excel(input_path, sheet = input_sheet) |>
    data.table::as.data.table()

  outcome_source <- if ("outcomesubsub" %in% names(dt)) "outcomesubsub" else "outcome"
  outcome_col <- derive_outcome_column(dt)
  dt <- derive_savings_outcome(dt, outcome_col)
  dt <- normalise_column_types(dt)

  list(
    data = dt,
    source = input_path,
    sheet = input_sheet,
    outcome_col = outcome_col,
    outcome_source = outcome_source
  )
}

prepare_coholding_samples <- function(dt, outcome_col = "outcomesubsub", outcome_source = "outcomesubsub") {
  required <- c("study_id", "savings_outcome", "yi", "vi")
  missing <- setdiff(required, names(dt))
  if (length(missing) > 0) {
    stop("Missing required columns: ", paste(missing, collapse = ", "), call. = FALSE)
  }

  if (!"author_short" %in% names(dt)) {
    if ("author" %in% names(dt)) {
      dt[, author_short := as.character(author)]
    } else {
      dt[, author_short := paste0("Study ", study_id)]
    }
  }

  dt <- copy(dt)
  dt <- dt[!is.na(study_id)]
  dt <- dt[!is.na(savings_outcome)]
  dt <- dt[savings_outcome %in% c(0, 1)]

  studies_with_both <- dt[, .(
    has_savings = any(savings_outcome == 1, na.rm = TRUE),
    has_debt = any(savings_outcome == 0, na.rm = TRUE)
  ), by = study_id][has_savings == TRUE & has_debt == TRUE, study_id]

  data <- dt[study_id %in% studies_with_both]
  data_debt <- data[savings_outcome == 0]
  data_savings <- data[savings_outcome == 1]

  outcome_sets <- select_increase_outcomes(outcome_source)

  debt_increase <- data[get(outcome_col) %in% outcome_sets$debt]
  savings_increase <- data[get(outcome_col) %in% outcome_sets$savings]

  studies_both_increase <- intersect(
    unique(debt_increase$study_id),
    unique(savings_increase$study_id)
  )

  data_24 <- data[
    study_id %in% studies_both_increase &
      get(outcome_col) %in% c(outcome_sets$debt, outcome_sets$savings)
  ]

  list(
    datafull = dt,
    data = data,
    dataset = data,
    data_debt = data_debt,
    data_savings = data_savings,
    debt_increase = debt_increase[study_id %in% studies_both_increase],
    savings_increase = savings_increase[study_id %in% studies_both_increase],
    data_24 = data_24,
    studies_with_both = studies_with_both,
    studies_both_increase = studies_both_increase,
    debt_outcomes = outcome_sets$debt,
    savings_outcomes = outcome_sets$savings
  )
}

prepare_coholding_data <- function(path = NULL, sheet = NULL) {
  raw <- read_coholding_raw(path, sheet)
  samples <- prepare_coholding_samples(raw$data, raw$outcome_col, raw$outcome_source)
  samples$meta <- list(
    source = raw$source,
    sheet = raw$sheet,
    outcome_col = raw$outcome_col,
    outcome_source = raw$outcome_source,
    created = as.character(Sys.time())
  )
  samples
}

save_coholding_data <- function(obj, path = COHOLDING_DATA_OBJECT) {
  ensure_project_dirs()
  saveRDS(obj, path)
  invisible(path)
}

load_coholding_data <- function(path = COHOLDING_DATA_OBJECT) {
  if (!file.exists(path)) {
    stop("Processed data not found at ", path, ". Run code/01-data_prep.R first.", call. = FALSE)
  }
  readRDS(path)
}

summarise_var <- function(x) {
  x <- x[!is.na(x)]
  if (length(x) == 0) {
    return(c(N = 0, Mean = NA_real_, Median = NA_real_, SD = NA_real_, Min = NA_real_, Max = NA_real_))
  }
  c(
    N = length(x),
    Mean = mean(x),
    Median = median(x),
    SD = stats::sd(x),
    Min = min(x),
    Max = max(x)
  )
}

study_ivw <- function(df) {
  dt <- data.table::as.data.table(df)
  dt <- dt[
    is.finite(yi) &
      is.finite(vi) &
      vi > 0 &
      !is.na(study_id)
  ]

  dt[, study_id := as.character(study_id)]
  dt[, author_short := as.character(author_short)]

  dt[, .(
    pooled = sum(yi / vi) / sum(1 / vi),
    se = sqrt(1 / sum(1 / vi))
  ), by = .(study_id, author_short)]
}

rve_eff <- function(data, study_id_var = "study_id", yi_var = "yi", vi_var = "vi") {
  robumeta::robu(
    formula = as.formula(paste(yi_var, "~ 1")),
    data = data,
    studynum = data[[study_id_var]],
    var.eff.size = data[[vi_var]],
    small = TRUE
  )
}

fit_domain_rve <- function(df, outcome_name) {
  mod <- rve_eff(df)
  est <- as.numeric(mod$reg_table$b.r[1])
  se <- as.numeric(mod$reg_table$SE[1])
  dfs <- as.numeric(mod$reg_table$dfs[1])
  tcrit <- stats::qt(0.975, df = dfs)

  tibble::tibble(
    outcome = outcome_name,
    method = "RVE",
    estimate = est,
    se = se,
    ci_lb = est - tcrit * se,
    ci_ub = est + tcrit * se,
    degrees_freedom = dfs,
    n_effects = nrow(df),
    n_studies = dplyr::n_distinct(df$study_id)
  )
}

fit_domain_fe <- function(df, outcome_name) {
  mod <- metafor::rma.uni(yi = yi, vi = vi, method = "FE", data = df)
  tibble::tibble(
    outcome = outcome_name,
    method = "Fixed effects",
    estimate = as.numeric(stats::coef(mod)),
    se = as.numeric(mod$se),
    ci_lb = as.numeric(mod$ci.lb),
    ci_ub = as.numeric(mod$ci.ub),
    degrees_freedom = NA_real_,
    n_effects = nrow(df),
    n_studies = dplyr::n_distinct(df$study_id)
  )
}

build_full_study_plot_data <- function(data_debt, data_savings) {
  debt <- study_ivw(data_debt) |>
    dplyr::rename(pooled_debt = pooled, se_debt = se)

  savings <- study_ivw(data_savings) |>
    dplyr::rename(pooled_savings = pooled, se_savings = se)

  dplyr::inner_join(debt, savings, by = c("study_id", "author_short")) |>
    dplyr::mutate(precision_weight = 1 / (se_debt^2 + se_savings^2))
}

build_increase_subset_results <- function(
  dataset,
  debt_outcomes = COHOLDING_DEBT_OUTCOMES,
  savings_outcomes = COHOLDING_SAVINGS_OUTCOMES
) {
  results_list <- list()

  for (label in names(FI_EXCLUSIONS)) {
    excluded <- FI_EXCLUSIONS[[label]]

    dat <- data.table::as.data.table(dataset) |>
      dplyr::mutate(study_id_num = as.numeric(study_id)) |>
      dplyr::filter(!study_id_num %in% excluded)

    debt_est <- dat |>
      dplyr::filter(outcomesubsub %in% debt_outcomes) |>
      study_ivw() |>
      dplyr::rename(
        pooled_effect_debt = pooled,
        pooled_se_debt = se
      )

    savings_est <- dat |>
      dplyr::filter(outcomesubsub %in% savings_outcomes) |>
      study_ivw() |>
      dplyr::rename(
        pooled_effect_savings = pooled,
        pooled_se_savings = se
      )

    merged <- debt_est |>
      dplyr::select(study_id, author_short, pooled_effect_debt, pooled_se_debt) |>
      dplyr::inner_join(
        savings_est |>
          dplyr::select(study_id, pooled_effect_savings, pooled_se_savings),
        by = "study_id"
      ) |>
      dplyr::mutate(
        precision_weight = 1 / (pooled_se_debt^2 + pooled_se_savings^2),
        subset = label
      )

    results_list[[label]] <- merged
  }

  all_results <- dplyr::bind_rows(results_list) |>
    dplyr::mutate(subset = factor(subset, levels = names(FI_EXCLUSIONS)))

  pooled_studies <- results_list[["All studies"]] |>
    dplyr::mutate(
      study_id_num = as.numeric(study_id),
      dot_group = dplyr::case_when(
        study_id_num %in% FI_GROUPS$banks ~ "Dropped: banks",
        study_id_num %in% FI_GROUPS$for_profit_mfis ~ "Dropped: for-profit MFIs",
        study_id_num %in% FI_GROUPS$non_profit_mfis ~ "Dropped: non-profit MFIs",
        TRUE ~ "Retained (full sample)"
      ),
      dot_group = factor(
        dot_group,
        levels = c(
          "Retained (full sample)",
          "Dropped: banks",
          "Dropped: for-profit MFIs",
          "Dropped: non-profit MFIs"
        )
      )
    )

  regressions <- purrr::map_dfr(names(results_list), function(label) {
    df <- results_list[[label]]
    fit <- stats::lm(
      pooled_effect_savings ~ pooled_effect_debt,
      data = df,
      weights = precision_weight
    )
    ci <- stats::confint(fit)["pooled_effect_debt", ]
    summary_fit <- summary(fit)

    tibble::tibble(
      subset = label,
      n_studies = nrow(df),
      slope = unname(stats::coef(fit)["pooled_effect_debt"]),
      intercept = unname(stats::coef(fit)["(Intercept)"]),
      ci_lb = unname(ci[1]),
      ci_ub = unname(ci[2]),
      p_value = unname(summary_fit$coefficients["pooled_effect_debt", "Pr(>|t|)"]),
      r2 = summary_fit$r.squared
    )
  })

  list(
    results_list = results_list,
    all_results = all_results,
    pooled_studies = pooled_studies,
    regressions = regressions
  )
}

classify_fi_binary <- function(study_id_num) {
  dplyr::if_else(
    study_id_num %in% unlist(FI_GROUPS, use.names = FALSE),
    "Any FI partner",
    "No FI partner"
  )
}

build_increase_fi_binary_results <- function(
  dataset,
  debt_outcomes = COHOLDING_DEBT_OUTCOMES,
  savings_outcomes = COHOLDING_SAVINGS_OUTCOMES
) {
  dat <- data.table::as.data.table(dataset) |>
    dplyr::mutate(study_id_num = as.numeric(study_id))

  debt_est <- dat |>
    dplyr::filter(outcomesubsub %in% debt_outcomes) |>
    study_ivw() |>
    dplyr::rename(
      pooled_effect_debt = pooled,
      pooled_se_debt = se
    )

  savings_est <- dat |>
    dplyr::filter(outcomesubsub %in% savings_outcomes) |>
    study_ivw() |>
    dplyr::rename(
      pooled_effect_savings = pooled,
      pooled_se_savings = se
    )

  pooled_studies <- debt_est |>
    dplyr::select(study_id, author_short, pooled_effect_debt, pooled_se_debt) |>
    dplyr::inner_join(
      savings_est |>
        dplyr::select(study_id, pooled_effect_savings, pooled_se_savings),
      by = "study_id"
    ) |>
    dplyr::mutate(
      study_id_num = as.numeric(study_id),
      precision_weight = 1 / (pooled_se_debt^2 + pooled_se_savings^2),
      fi_group = classify_fi_binary(study_id_num),
      fi_group = factor(fi_group, levels = FI_BINARY_LEVELS)
    )

  interaction_fit <- stats::lm(
    pooled_effect_savings ~ pooled_effect_debt * fi_group,
    data = pooled_studies,
    weights = precision_weight
  )
  interaction_summary <- summary(interaction_fit)
  interaction_coefs <- stats::coef(interaction_fit)
  interaction_vcov <- stats::vcov(interaction_fit)
  residual_df <- stats::df.residual(interaction_fit)
  interaction_term <- "pooled_effect_debt:fi_groupAny FI partner"

  contrast_estimate <- function(contrast) {
    estimate <- sum(contrast * interaction_coefs)
    se <- sqrt(as.numeric(t(contrast) %*% interaction_vcov %*% contrast))
    t_value <- estimate / se
    p_value <- 2 * stats::pt(-abs(t_value), residual_df)
    ci <- estimate + c(-1, 1) * stats::qt(0.975, residual_df) * se
    list(estimate = estimate, se = se, t_value = t_value, p_value = p_value, ci = ci)
  }

  slope_vector <- function(label) {
    contrast <- stats::setNames(rep(0, length(interaction_coefs)), names(interaction_coefs))
    contrast["pooled_effect_debt"] <- 1
    if (label == "Any FI partner") {
      contrast[interaction_term] <- 1
    }
    contrast
  }

  intercept_vector <- function(label) {
    contrast <- stats::setNames(rep(0, length(interaction_coefs)), names(interaction_coefs))
    contrast["(Intercept)"] <- 1
    if (label == "Any FI partner") {
      contrast["fi_groupAny FI partner"] <- 1
    }
    contrast
  }

  regressions <- purrr::map_dfr(FI_BINARY_LEVELS, function(label) {
    slope_info <- contrast_estimate(slope_vector(label))
    intercept_info <- contrast_estimate(intercept_vector(label))
    group_fit <- stats::lm(
      pooled_effect_savings ~ pooled_effect_debt,
      data = pooled_studies |> dplyr::filter(fi_group == label),
      weights = precision_weight
    )

    tibble::tibble(
      fi_group = label,
      n_studies = sum(pooled_studies$fi_group == label),
      slope = slope_info$estimate,
      intercept = intercept_info$estimate,
      slope_se = slope_info$se,
      ci_lb = unname(slope_info$ci[1]),
      ci_ub = unname(slope_info$ci[2]),
      p_value = slope_info$p_value,
      r2 = summary(group_fit)$r.squared
    )
  })

  slope_difference <- tibble::tibble(
    comparison = "Any FI partner vs No FI partner",
    slope_difference = unname(stats::coef(interaction_fit)[interaction_term]),
    se = unname(interaction_summary$coefficients[interaction_term, "Std. Error"]),
    t_value = unname(interaction_summary$coefficients[interaction_term, "t value"]),
    p_value = unname(interaction_summary$coefficients[interaction_term, "Pr(>|t|)"])
  )

  list(
    pooled_studies = pooled_studies,
    regressions = regressions,
    interaction_model = broom::tidy(interaction_fit),
    slope_difference = slope_difference
  )
}

fit_mv_re_study_predictions <- function(debt_df, savings_df) {
  prep <- function(df) {
    df |>
      dplyr::mutate(
        study_id = as.character(study_id),
        author_short = as.character(author_short),
        yi = as.numeric(yi),
        vi = as.numeric(vi)
      ) |>
      dplyr::filter(is.finite(yi), is.finite(vi), vi > 0) |>
      dplyr::group_by(study_id) |>
      dplyr::mutate(effect_id = dplyr::row_number()) |>
      dplyr::ungroup()
  }

  debt <- prep(debt_df) |>
    dplyr::transmute(study_id, effect_id, author_short, outcome = "Debt", yi, vi)
  savings <- prep(savings_df) |>
    dplyr::transmute(study_id, effect_id, author_short, outcome = "Savings", yi, vi)

  dat <- dplyr::bind_rows(debt, savings) |>
    dplyr::mutate(effect_id = as.character(effect_id))
  labels <- dat |>
    dplyr::distinct(study_id, author_short)

  fit <- metafor::rma.mv(
    yi = dat$yi,
    V = dat$vi,
    mods = ~ outcome - 1,
    random = ~ outcome | study_id,
    struct = "UN",
    method = "REML",
    data = dat
  )

  re_all <- ranef(fit)
  tab <- as.data.frame(re_all[["~outcome | study_id"]])

  re_wide <- tibble::tibble(
    rowlab = rownames(tab),
    blup = tab$intrcpt
  ) |>
    tidyr::separate(rowlab, into = c("outcome", "study_id"), sep = "\\|") |>
    dplyr::mutate(
      outcome = stringr::str_trim(outcome),
      study_id = stringr::str_trim(study_id)
    ) |>
    tidyr::pivot_wider(names_from = outcome, values_from = blup)

  mu <- stats::coef(fit)
  plot_df <- re_wide |>
    dplyr::left_join(labels, by = "study_id") |>
    dplyr::mutate(
      debt_total = Debt + unname(mu["outcomeDebt"]),
      savings_total = Savings + unname(mu["outcomeSavings"])
    )

  ols <- stats::lm(savings_total ~ debt_total, data = plot_df)
  ci <- stats::confint(ols)["debt_total", ]

  list(
    fit = fit,
    plot_df = plot_df,
    regression = tibble::tibble(
      slope = unname(stats::coef(ols)["debt_total"]),
      ci_lb = unname(ci[1]),
      ci_ub = unname(ci[2]),
      p_value = unname(summary(ols)$coefficients["debt_total", "Pr(>|t|)"]),
      r2 = summary(ols)$r.squared,
      n_studies = nrow(plot_df),
      pooled_debt = unname(mu["outcomeDebt"]),
      pooled_savings = unname(mu["outcomeSavings"])
    )
  )
}

save_figure <- function(plot, stem, width = 12, height = 10, dpi = 300) {
  ggplot2::ggsave(paste0(stem, ".png"), plot = plot, width = width, height = height, dpi = dpi)
  ggplot2::ggsave(paste0(stem, ".pdf"), plot = plot, width = width, height = height)
}
