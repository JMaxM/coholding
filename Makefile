# Makefile - coholding
# Usage: make [target]
# Run `make help` to see available targets.
#
# Pipeline:
#
#   input/          source data and coding files
#     |
#   code/01-*.R     load, clean, and construct analysis sample -> temp/
#     |
#   code/02-*.R     study-level and meta-analytic analyses -> temp/, output/
#     |
#   code/03-*.R     paper-ready figures and tables -> output/
#     |
#   paper/          manuscript drafts and final figures/tables
#

.PHONY: all setup install data analysis figures publication-bias output paper clean help

## all: Run the reproducible pipeline through figures and tables
all: output

## setup: Create required project directories
setup:
	mkdir -p code/functions dev-notes input literature output/figures output/tables paper/drafts paper/figures paper/tables temp

## install: Install/load R package dependencies
install:
	Rscript code/00-install_packages.R

## data: Load and prepare the analysis data -> temp/
data: setup code/01-data_prep.R code/functions/coholding_helpers.R
	Rscript code/01-data_prep.R

## analysis: Run core analysis and table scripts
analysis: data
	Rscript code/02-descriptives.R
	Rscript code/02-pooled_effects.R
	Rscript code/02-publication_bias_pet_peese.R
	Rscript code/02-slope_difference_tests.R

## publication-bias: Run the slower Andrews-Kasy publication-bias correction
publication-bias: data
	Rscript code/02-publication_bias_andrews_kasy.R

## figures: Build paper-ready figures
figures: data
	Rscript code/03-figure_1_all_outcomes.R
	Rscript code/03-figure_2_increase_outcomes.R
	Rscript code/03-appendix_figures_mv_re.R

## output: Build all regular outputs
output: analysis figures

## paper: Copy generated outputs into paper folders
paper:
	cp -u output/figures/*.pdf paper/figures/ 2>/dev/null || true
	cp -u output/tables/* paper/tables/ 2>/dev/null || true

## clean: Remove generated outputs and temporary files
clean:
	rm -rf output/figures/* output/tables/* temp/*

## help: Show available make targets
help:
	@grep -E '^## ' Makefile | sed 's/## //'
