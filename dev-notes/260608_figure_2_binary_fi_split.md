# Session: Figure 2 Binary FI Split

**Date:** 2026-06-08

## Context

The old Figure 2 showed four overlapping exclusion-sequence regression lines:
all studies, excluding banks, excluding for-profit MFIs, and excluding all
financial-institution partners. Follow-up checks showed that those plotted
slopes were not individually significant and that pairwise comparisons between
overlapping exclusion samples were hard to interpret.

## Decision

Figure 2 now uses a cleaner non-overlapping split:

- no financial-institution partner;
- any financial-institution partner, pooling banks, for-profit MFIs, and
  non-profit MFIs.

This directly tests whether the study-level savings-on-debt slope differs
between studies with and without any FI partner.

## Results

- No FI partner: 9 studies, slope = -0.309, p = 0.486.
- Any FI partner: 15 studies, slope = 0.889, p = 0.018.
- Slope difference: 1.198, p = 0.044.

The result supports the implementer-incentives interpretation but should still
be described as suggestive because the increase-outcome sample is small.

## Files Updated

- `code/functions/coholding_helpers.R`: added binary FI grouping and model helper.
- `code/02-slope_difference_tests.R`: now reports the binary FI interaction test.
- `code/03-figure_2_increase_outcomes.R`: now plots two non-overlapping FI groups.
- `paper/main.tex`: updated Figure 2 text, note, and interpretation.
- `paper/figures/figure_2_increase_outcomes.pdf`: replaced with the new figure.

The previous active Figure 2 and slope-test scripts were archived under
`code/legacy/original_scripts/` with `exclusion_sequence_260608` suffixes.

## Validation

Ran:

- `Rscript code/02-slope_difference_tests.R`
- `Rscript code/03-figure_2_increase_outcomes.R`
- `git diff --check`

`Rscript` was run through the local R installation path:
`C:\Program Files\R\R-4.3.1\bin\Rscript.exe`.
