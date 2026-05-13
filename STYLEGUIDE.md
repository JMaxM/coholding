# Repository Style Guide

This project follows the R research-code conventions used in `../economic-effects-fin-ed-meta`. Keep the style boring, explicit, and reproducible.

## Directory Pattern

```text
code/             Source scripts and helper functions
input/            Source data and coding files
temp/             Intermediate objects, ignored by git
output/figures/   Generated figures, ignored by git
output/tables/    Generated tables, ignored by git
paper/            Manuscript drafts and paper-ready assets
dev-notes/        Timestamped session notes
literature/       Reference material
```

## Script Naming

- `00-`: setup and package installation
- `01-`: data preparation
- `02-`: estimation and robustness analyses
- `03-`: figures, tables, and paper outputs

Use descriptive snake_case names, for example:

```text
01-data_prep.R
02-study_level_effects.R
03-figures.R
```

## R Script Header

```r
###
# NN - Script Title
# YYMMDD
###

pacman::p_load(data.table, ggplot2)

# 0 - settings ----
# 1 - load data ----
# 2 - process ----
# 3 - output ----
```

## R Conventions

- Use relative paths from the repository root.
- Do not use `setwd()`.
- Prefer `data.table` for data manipulation.
- Use snake_case for objects and functions.
- Use clear prefixes where useful: `dt_` for data tables, `fig_` for plots, `mod_` for models.
- Create output directories at script start.
- Save figures as both `.png` and `.pdf`.
- Save intermediate R objects as `.rds` in `temp/`.
- Keep code comments focused on analytical decisions, not obvious syntax.

## Output Naming

Date-prefix generated outputs when they may be used in the manuscript:

```text
output/figures/260512_study_level_all_outcomes.pdf
output/tables/260512_descriptive_statistics.csv
```

## Reproducibility

- Every script should run from the command line with `Rscript`.
- Scripts should fail with clear messages when required input files are missing.
- Generated files belong in `output/` or `temp/`, not in `code/`.
- Keep the source data path and any upstream extract from `economic-effects-fin-ed-meta` documented.

## Development Notes

Use `dev-notes/YYMMDD_HHMM_short_description.md` to record non-trivial decisions, open issues, and next steps. This is especially useful when changing coding rules, sign conventions, sample restrictions, or robustness specifications.
