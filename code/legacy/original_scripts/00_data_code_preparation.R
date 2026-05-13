library(readxl)
library(metafor)
library(robumeta)
library(dplyr)
library(ggplot2)
library(tidyr)
library(tidyverse)
library(rjags)
library(RoBMA)
library(car)
library(knitr)
library(stringr)
library(purrr)
library(broom)
library(gridExtra)
library(ggthemes)
library(ggrepel)
library(tibble)  
library(clubSandwich)



# Function for Robust Variance Estimation (RVE)
rve_eff <- function(data, study_id_var = "study_id", yi_var = "yi", vi_var = "vi") {
  robu(
    formula = as.formula(paste(yi_var, "~ 1")),
    data = data,
    studynum = data[[study_id_var]],
    var.eff.size = data[[vi_var]]
  )
}

# Load the data
datafull <- read_excel("data/MetaAnalysis_dataset_251015.xlsx", sheet = "Data")



#remove financial knowledge/ risk aversion/ time preference effects
datafull <- datafull %>% filter(savings_outcome != "x")

# Convert variables to appropriate types
factor_vars <- c('author', 'country', 'country_income', 'year', 'delivery',
                 'instructor', 'collection', 'subgroup', 'group', 'format', 'focus_tag')
numeric_vars <- c('study_id', 'budgeting',	'saving',	'credit',	'products',	'insurance',	'interactive',	'roleplaying',	'oneonone',	'nudges',	'edutainment',
                  'n_sessions', 'hours_pS', 'total_time', 'time_span', 'finlit',	'selfcontrol',	'discount',
                  'tech', 'age_mean', 'entrepreneurs', 'education', 'f_lit_high',
                  'gender_m', 'clustered', 'attrition', 'measure_time', 'cost',
                  'n_t', 'n_c', 'sample', 'full_sample', 'savings_outcome',
                  'unclear', 'adjusted', 'control_mean', 'regression_c', 'SE',
                  'sei', 'Seg', 'inverseSEg', 'yi', 'lb', 'ub', 'vi')

datafull <- datafull %>%
  mutate(across(all_of(factor_vars), as.factor)) %>%
  mutate(across(all_of(numeric_vars), as.numeric))


###############################################################################
####################################Subsets####################################
###############################################################################

studies_with_both <- datafull %>%
  group_by(study_id) %>%
  summarize(
    has_savings = any(savings_outcome == 1),
    has_debt = any(savings_outcome == 0)
  ) %>%
  filter(has_savings & has_debt) %>%
  pull(study_id)

# Create subset containing all observations from these studies
data <- datafull %>%
  filter(study_id %in% studies_with_both)

dataset <- data
data_debt <- data %>%
  filter(savings_outcome == 0)

data_savings <- data %>%
  filter(savings_outcome == 1)






# --- define increase-outcome sets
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

# --- increase-only domain subsets
debt_increase <- dataset %>%
  filter(outcomesubsub %in% debt_outcomes)

savings_increase <- dataset %>%
  filter(outcomesubsub %in% savings_outcomes)

# --- studies that have BOTH debt-increase and savings-increase outcomes
studies_both_increase <- intersect(
  unique(debt_increase$study_id),
  unique(savings_increase$study_id)
)

# --- recreate data_24:
# only increase-coded outcomes from those 24 studies
data_24 <- dataset %>%
  filter(
    study_id %in% studies_both_increase,
    outcomesubsub %in% c(debt_outcomes, savings_outcomes)
  )

nrow(data_24)
nrow(debt_increase)
nrow(savings_increase)
nrow(debt_increase) + nrow(savings_increase)

table(data_24$outcomesubsub %in% debt_outcomes | data_24$outcomesubsub %in% savings_outcomes)

data_24 %>%
  summarise(
    total_effects = n(),
    debt_increase_effects = sum(outcomesubsub %in% debt_outcomes),
    savings_increase_effects = sum(outcomesubsub %in% savings_outcomes),
    increase_total = sum(outcomesubsub %in% c(debt_outcomes, savings_outcomes))
  )












