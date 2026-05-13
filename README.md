# Financial Education and the Co-Holding Puzzle

This repository contains the project infrastructure for the co-holding puzzle subanalysis of the broader financial education meta-analysis.

The paper asks whether financial education reduces the tendency to hold low-return savings while also holding costly debt. The current manuscript studies RCTs that report both savings and borrowing outcomes, then examines whether estimated savings effects and debt effects move together across studies.

## Current Manuscript

- Title: `Financial education and the co-holding puzzle`
- Authors: Lukas Menkhoff and Maximilian Michael
- Current draft: `paper/drafts/Co-holding-110326 edit Max.docx`
- Draft date in manuscript: March 11, 2026

## Research Design

The analysis is based on randomized controlled trials of financial education that report both savings-related and debt-related outcomes. The current draft reports 36 RCT studies, 463 effect sizes, and about 210,000 participants.

The main analysis constructs study-level estimates for debt and savings domains and regresses study-level savings effects on study-level debt effects using precision-based weights. Robustness checks include RVE pooled effects, bivariate random-effects models, PET-PEESE, and Andrews-Kasy publication-bias correction.

## Repository Structure

```text
coholding/
|-- code/                  # R scripts, numbered by pipeline stage
|   |-- functions/         # Reusable R helper functions
|   `-- legacy/            # Archived original scripts
|-- input/                 # Source data, coding files, and upstream extracts
|-- output/
|   |-- figures/           # Generated figures, PNG/PDF
|   `-- tables/            # Generated tables, CSV/TeX/etc.
|-- temp/                  # Intermediate .rds files and scratch outputs
|-- dev-notes/             # Timestamped session notes
|-- literature/            # Key papers, appendices, and replication material
|-- paper/
|   |-- drafts/            # Word/LaTeX manuscript drafts
|   |-- figures/           # Paper-ready copied figures
|   `-- tables/            # Paper-ready copied tables
|-- CLAUDE.md              # Project context for AI coding assistants
|-- AGENTS.md              # Agent workflow, validation, and review rules
|-- STYLEGUIDE.md          # Local R/research-code conventions
|-- Makefile               # Build orchestration
`-- coholding.Rproj        # RStudio project file
```

## Data

Current local input:

- `input/MetaAnalysis_dataset_251015.xlsx`, sheet `Data`

## Pipeline

The code pipeline is intentionally aligned with `economic-effects-fin-ed-meta`:

| Stage | Prefix | Purpose |
|-------|--------|---------|
| Setup | `00-` | Install/load packages and shared dependencies |
| Data | `01-` | Load source data, filter studies, construct analysis sample |
| Analysis | `02-` | Estimate pooled effects, publication bias, and robustness checks |
| Output | `03-` | Generate paper-ready figures and tables |

Current active scripts:

```text
00-install_packages.R
01-data_prep.R
02-descriptives.R
02-pooled_effects.R
02-publication_bias_pet_peese.R
02-publication_bias_andrews_kasy.R
02-slope_difference_tests.R
03-figure_1_all_outcomes.R
03-figure_2_increase_outcomes.R
03-appendix_figures_mv_re.R
```

The original scripts added to the repository are preserved in `code/legacy/original_scripts/`. The active scripts are self-contained, run from the project root, and save intermediate objects to `temp/` and final outputs to `output/`.

## Reproduction

1. Install R 4.x.
2. Place the coholding analysis data in `input/`. If no local file is present, `code/01-data_prep.R` falls back to `../economic-effects-fin-ed-meta/input/260204_MetaAnalysis_dataset_2.0.xlsx` when available.
3. Run `Rscript code/00-install_packages.R`.
4. Run scripts in numbered order, or use `make output`.
5. Run the slower Andrews-Kasy correction separately with `make publication-bias` or `Rscript code/02-publication_bias_andrews_kasy.R`.

## Requirements

Core R packages are listed in `code/00-install_packages.R`. Expected packages include `data.table`, `readxl`, `dplyr`, `tidyr`, `ggplot2`, `ggrepel`, `metafor`, `robumeta`, `broom`, and related tidyverse utilities.

## Authors

- Lukas Menkhoff
- Maximilian Michael
