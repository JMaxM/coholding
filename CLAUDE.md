## User And Collaboration Profile

The user is a German PhD candidate in economics working on development economics, empirical research, causal inference, meta-analysis, and academic writing. Use a professional, direct, research-collaborator tone. Be precise, critical where needed, and explicit about uncertainty. Prefer practical implementation over generic advice.

The user primarily works in R, Excel, Word, PowerPoint, GitHub repositories, and VS Code. For code, favor readable R scripts, transparent assumptions, relative paths, and workflow improvements that make the project easier to reproduce.

## Project Overview

### Financial Education And The Co-Holding Puzzle

**Authors:** Lukas Menkhoff and Maximilian Michael

**Type:** Meta-analysis subanalysis / short paper

**Current draft:** `paper/drafts/Co-holding-110326 edit Max.docx`

**Relationship to parent project:** This repository is a focused subanalysis related to `../economic-effects-fin-ed-meta`, the broader meta-analysis on economic effects of financial education. Treat that sibling repository as an upstream template and data/code reference. Do not edit the sibling repository unless the user explicitly asks.

### Research Question

Many individuals hold low-return liquid assets while also holding high-interest debt. This is the co-holding puzzle. The paper asks whether financial education reduces this puzzle by changing the joint pattern of savings and borrowing outcomes.

The manuscript uses RCTs of financial education that report both savings and borrowing outcomes. Because the studies rarely measure individual-level co-holding directly, the analysis uses indirect evidence from the cross-study relationship between estimated savings effects and borrowing/debt effects.

### Current Manuscript Facts

- 36 RCT studies
- 463 coded effect sizes in the broad sample
- About 210,000 participants
- 24 studies and 190 effect sizes in the debt-and-savings-increase subsample
- Draft date: March 11, 2026
- JEL: G51, G53, D14

### Current Main Findings

- Financial education has clearer positive average effects on savings than on debt outcomes.
- In the full study-level aggregation, savings and debt effects are positively associated.
- In the debt-and-savings-increase subsample, the association remains positive but is statistically weaker.
- When progressively excluding financial institution implementers, the association weakens and becomes negative in the non-financial-institution sample.
- The interpretation is suggestive: financial education may moderate co-holding when the intervention is not delivered by actors with incentives to increase borrowing.

### Important Caveats

- The study-level design cannot directly test individual-level co-holding.
- Borrowing outcomes are directionally ambiguous: more borrowing can be good or bad depending on product, purpose, and intervention goal.
- The financial-institution exclusion sequence is a proxy for borrowing incentives, not a clean randomized moderator.
- Small subsamples, especially the non-financial-institution sample, should not be overinterpreted.
- Bivariate random-effects predictions partly reflect model-imposed cross-domain shrinkage.

## Repository Structure

```text
code/                  R scripts, numbered by pipeline stage
code/functions/        Shared helper functions
input/                 Source data, coding files, upstream extracts
output/figures/        Generated figures
output/tables/         Generated tables
temp/                  Intermediate files and scratch outputs
dev-notes/             Timestamped session notes
literature/            Papers, appendices, replication material
paper/drafts/          Word/LaTeX manuscript drafts
paper/figures/         Paper-ready figure copies
paper/tables/          Paper-ready table copies
```

## Expected Pipeline

Use the same staged convention as the main meta-analysis project:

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

Scripts should be self-contained and runnable from the project root. `01-` scripts save cleaned analysis objects to `temp/`. `02-` scripts load from `temp/` and save model results or diagnostics back to `temp/` or `output/`. `03-` scripts create publication-ready artifacts in `output/figures/` and `output/tables/`.

The original scripts added before reorganization are archived in `code/legacy/original_scripts/`. Use them as provenance/reference only; the active pipeline lives directly in `code/`.

## R Conventions

- Use R as the primary language.
- Prefer `data.table` for data work; `dplyr` is acceptable when it improves clarity.
- Use `pacman::p_load()` or the existing package-loading pattern.
- Use relative paths from the repository root.
- Do not use `setwd()` inside scripts.
- Create output directories inside scripts with `dir.create(..., recursive = TRUE, showWarnings = FALSE)`.
- Save figures as both PNG for inspection and PDF for paper use.
- Keep generated files in `output/` and `temp/`.
- Do not write generated artifacts into `code/`.

## Analysis Gotchas

- Preserve the distinction between all debt/savings outcomes and increase-only outcomes.
- Document every sign reversal. A positive sign should mean an intended or beneficial change only when that coding is justified.
- Keep debt-management outcomes separate from debt-increase outcomes when the research question requires it.
- Keep the financial institution partner categories explicit: bank, for-profit MFI, non-profit MFI, and no FI partner.
- Use precision weighting consistently and document how combined uncertainty is computed for study-level regressions.
- When using RVE, cluster at the study level and report small-sample corrections where relevant.
- When using publication-bias corrections, report qualitative robustness rather than overclaiming exact corrected magnitudes.

## Writing Guidance

The paper should stay cautious and economical. The key contribution is not that financial education definitively solves co-holding, but that program purpose and implementer incentives appear central to whether savings increases come with more or less borrowing.

When editing the manuscript, preserve the distinction between:

- individual-level co-holding, which the paper cannot directly observe;
- study-level joint movement in savings and debt effects, which the paper estimates;
- program-intent heterogeneity, proxied through implementer type.
