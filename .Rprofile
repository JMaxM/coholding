# .Rprofile - R startup configuration for the Coholding Puzzle project.
# Loaded automatically when R starts in this directory.

# Activate renv if present.
# source("renv/activate.R")

options(repos = c(CRAN = "https://cloud.r-project.org"))

options(
  warn = 1,
  scipen = 999,
  digits = 4,
  stringsAsFactors = FALSE
)

local_lib <- file.path(getwd(), "temp", "r_libs")
dir.create(local_lib, recursive = TRUE, showWarnings = FALSE)
.libPaths(c(local_lib, .libPaths()))

if (!requireNamespace("pacman", quietly = TRUE)) {
  install.packages("pacman")
}

message("Coholding Puzzle R environment ready.")
