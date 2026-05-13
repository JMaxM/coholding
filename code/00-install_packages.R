###
# 00 - Install Packages
# 260512
###

local_lib <- file.path(getwd(), "temp", "r_libs")
dir.create(local_lib, recursive = TRUE, showWarnings = FALSE)
.libPaths(c(local_lib, .libPaths()))

if (!requireNamespace("pacman", quietly = TRUE)) {
  install.packages("pacman")
}

pacman::p_load(
  data.table,
  readxl,
  dplyr,
  tidyr,
  purrr,
  tibble,
  ggplot2,
  ggrepel,
  scales,
  stringr,
  broom,
  metafor,
  robumeta,
  RColorBrewer
)
