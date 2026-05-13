# Legacy Scripts

This folder preserves the scripts that were added before the project was reorganized into a staged pipeline.

The active scripts now live directly in `code/` and source shared logic from `code/functions/coholding_helpers.R`. The legacy scripts are useful for checking original calculations, naming choices, and exploratory variants, but they generally assume an interactive R workspace and should not be treated as the reproducible pipeline.

Notable legacy variants:

- `02_figure_1_old_weights.R` and `02_figure_2_old_weights.R` use the older multilevel/fixed-effect weighting approach.
- `03_publication_bias.R` and `03_publication_bias_old.R` include exploratory RoBMA/PET-PEESE code.
- `03_publication_bias_AK.R` contains the original Andrews-Kasy implementation.
