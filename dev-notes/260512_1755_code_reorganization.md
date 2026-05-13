# Session: Code Reorganization

**Date:** 2026-05-12 17:55

## Context

The user added the original co-holding analysis scripts. These scripts were useful but assumed an interactive R workspace, repeated outcome lists and financial-institution exclusion IDs, and wrote figures to the repository root.

## What Was Done

- Preserved the original scripts in `code/legacy/original_scripts/`.
- Added shared project helpers in `code/functions/coholding_helpers.R`.
- Created an active staged pipeline:
  - `01-data_prep.R`
  - `02-descriptives.R`
  - `02-pooled_effects.R`
  - `02-publication_bias_pet_peese.R`
  - `02-publication_bias_andrews_kasy.R`
  - `02-slope_difference_tests.R`
  - `03-figure_1_all_outcomes.R`
  - `03-figure_2_increase_outcomes.R`
  - `03-appendix_figures_mv_re.R`
- Updated `Makefile`, `README.md`, `CLAUDE.md`, and `AGENTS.md` to reflect the active scripts.
- Updated `.Rprofile` and `00-install_packages.R` to use a project-local R library under `temp/r_libs`.
- Added `Rplots.pdf` to `.gitignore` and removed the generated root-level copy.

## Key Decisions

- Kept the manuscript's original increase-outcome lists. A broader fallback list initially expanded the increase-only sample to 28 studies; reverting to the original coding restores the manuscript sample of 24 studies and 190 effects.
- Made the data-prep script save one canonical object at `temp/coholding_data.rds`.
- Kept generated figures and tables in `output/`.
- Made the Andrews-Kasy script robust to singular subsamples by recording the error for the failed subsample instead of aborting.

## Validation

Ran:

- `Rscript code/00-install_packages.R`
- `Rscript code/01-data_prep.R`
- `Rscript code/02-descriptives.R`
- `Rscript code/02-pooled_effects.R`
- `Rscript code/02-publication_bias_pet_peese.R`
- `Rscript code/02-publication_bias_andrews_kasy.R`
- `Rscript code/02-slope_difference_tests.R`
- `Rscript code/03-figure_1_all_outcomes.R`
- `Rscript code/03-figure_2_increase_outcomes.R`
- `Rscript code/03-appendix_figures_mv_re.R`

Main checks:

- Full sample: 36 studies, 463 effects.
- Increase-only sample: 24 studies, 190 effects.
- Figure 1 slope: 1.214 with 95% CI [0.420, 2.008].
- Figure 2 slopes: 0.394, 0.234, 0.123, and -0.309 across the exclusion sequence.
- MV-RE slopes: 1.46 for all outcomes and 2.06 for increase-only outcomes.

## Open Issue

The Andrews-Kasy correction fails for the debt-increase subsample because the clustered covariance matrix is computationally singular. The script now records this in `output/tables/publication_bias_andrews_kasy.csv`; the full-sample debt and savings corrections run successfully.
