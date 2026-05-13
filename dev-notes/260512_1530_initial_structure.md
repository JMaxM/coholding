# Session: Initial Structure

**Date:** 2026-05-12 15:30

## Context

Created the initial project structure for the co-holding puzzle subanalysis, using `../economic-effects-fin-ed-meta` as the template.

## Manuscript Context Read

The current draft is titled `Financial education and the co-holding puzzle` by Lukas Menkhoff and Maximilian Michael. It studies RCTs that report both savings and borrowing outcomes and uses study-level relationships between savings effects and debt effects as indirect evidence on whether financial education can moderate co-holding.

Key details from the draft:

- 36 RCT studies and 463 effect sizes in the broad sample.
- 24 studies and 190 effect sizes in the debt-and-savings-increase subsample.
- Main study-level relationship is positive in the full sample.
- The relationship weakens as financial institution implementers are excluded and becomes negative in the no-FI-partner subsample.
- The evidence is suggestive because the data do not observe individual-level co-holding directly.

## Structure Created

- `code/` and `code/functions/`
- `input/`
- `output/figures/` and `output/tables/`
- `temp/`
- `paper/drafts/`, `paper/figures/`, and `paper/tables/`
- `literature/`
- `dev-notes/`

## Files Added

- `.gitignore`
- `.Rprofile`
- `Makefile`
- `README.md`
- `CLAUDE.md`
- `AGENTS.md`
- `STYLEGUIDE.md`
- `coholding.Rproj`
- `code/00-install_packages.R`

## File Moved

- Moved `Co-holding-110326 edit Max.docx` to `paper/drafts/Co-holding-110326 edit Max.docx`.

## Next Steps

1. Add or document the analysis input data source.
2. Implement `code/01-data_prep.R`.
3. Implement the study-level effects script and reproduce Figures 1 and 2.
4. Add table-generation scripts for descriptive statistics and appendix tables.
