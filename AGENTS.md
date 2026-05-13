## Purpose

This file gives coding agents project-specific operating rules for the `coholding` repository. Read it together with `CLAUDE.md`, `README.md`, and the most recent file in `dev-notes/` before making substantive changes.

## First Steps For Every Session

1. Check `git status --short`.
2. Read `CLAUDE.md` for project context and current caveats.
3. Inspect the relevant scripts or manuscript files before editing.
4. If using data or code from `../economic-effects-fin-ed-meta`, treat that repository as upstream reference material. Do not modify it unless explicitly asked.

## Project Layout

- `code/`: version-controlled R scripts.
- `code/functions/`: reusable helper functions.
- `code/legacy/original_scripts/`: archived original scripts; reference only.
- `input/`: source datasets, coding files, and upstream extracts.
- `temp/`: intermediate/generated files, ignored by git.
- `output/figures/`: generated figures, ignored except placeholders.
- `output/tables/`: generated tables, ignored except placeholders.
- `paper/drafts/`: manuscript drafts, including the current Word draft.
- `paper/figures/` and `paper/tables/`: paper-ready copies of generated outputs.
- `dev-notes/`: timestamped notes that preserve decisions and session context.
- `literature/`: papers, appendices, and replication material.

## Coding Standards

- Primary language is R.
- Follow the numbered script convention: `00-`, `01-`, `02-`, `03-`.
- Use relative paths from the project root.
- Do not call `setwd()` in scripts.
- Prefer `data.table` and clear snake_case names.
- Keep scripts self-contained and runnable with `Rscript path/to/script.R`.
- Put generated objects in `temp/` and final artifacts in `output/`.
- Do not write generated files into `code/`.
- Add comments only when they clarify non-obvious analytical choices.

## Validation

Use the narrowest validation that matches the change.

- Structure-only changes: run `git status --short` and inspect the tree.
- Package changes: run `Rscript code/00-install_packages.R` if package installation/loading is relevant.
- Data-prep changes: run `Rscript code/01-data_prep.R`.
- Analysis changes: run the affected `code/02-*.R` script and any downstream `code/03-*.R` script.
- Full regular pipeline: run `make output`.
- Slower Andrews-Kasy check: run `make publication-bias`.

If a command cannot run because data are missing, report the missing file path and the script or target that requires it.

## Manuscript And Research Rules

- The current manuscript draft is `paper/drafts/Co-holding-110326 edit Max.docx`.
- Keep claims aligned with the evidence. The study-level data are suggestive and cannot prove individual-level co-holding reductions.
- Preserve the distinction between all debt/savings outcomes and debt/savings increase outcomes.
- Document sign conventions, especially when debt distress, delinquency, repayment, or default outcomes are reverse-coded.
- Treat implementer type as a proxy for borrowing incentives, not as causal evidence by itself.

## Git Hygiene

- Never revert user changes unless explicitly instructed.
- Avoid broad formatting churn.
- Keep changes scoped to the requested task.
- Do not commit generated `output/` or `temp/` contents.
- If adding large source data to `input/`, confirm with the user first unless the file is clearly part of the intended replication package.

## Expected Commands

```bash
make setup
Rscript code/00-install_packages.R
Rscript code/01-data_prep.R
Rscript code/02-pooled_effects.R
Rscript code/03-figure_1_all_outcomes.R
```

Not all commands are expected to work until the corresponding scripts and input data are added.
