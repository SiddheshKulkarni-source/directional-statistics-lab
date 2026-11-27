# Directional Statistics Lab (v0.2.0 release candidate)

A lightweight **base R** teaching companion for an educational article on directional statistics. This is a collection of reproducible demonstrations, **not** an installable R package or Shiny app.

## Run

1. Download the repository ZIP and extract it, or clone the repository.
2. Open R or RStudio; set the working directory to the extracted repository folder (the folder containing `README.md`).
3. Run:

```r
source('R/run_all.R')
```

Five PNG teaching figures will be created under `figures/`. No extra R packages are required to run the examples.

## Scripts

- `R/01_circular_statistics.R`: circular mean, resultant length, and variance, including an undefined-mean edge case.
- `R/02_jfk_wind.R`: real JFK wind data, arithmetic-mean coding problem, local angle recoding, and circular mean; produces two teaching figures.
- `R/03_von_mises.R`: von Mises densities for different concentrations.
- `R/04_axial_statistics.R`: 180-degree equivalence of axes; angle doubling and orientation-matrix eigenvector estimators.
- `R/05_cosine_similarity.R`: unit-vector geometry using illustrative iris measurements and the article's constructed document vectors (not learned AI embeddings).

- `R/06_edge_case_tests.R`: targeted numerical and edge-case validation (46 checks, including the original 38).

## Validation

Run from the repository root in a fresh R session:

```r
source("R/06_edge_case_tests.R")
```

The suite prints a pass/fail summary and stops if an assertion fails. It also regenerates the teaching figures. These are targeted checks, not a full software audit. The axial and normalization demonstration functions are intended for valid inputs; they do not comprehensively validate malformed or degenerate inputs.

## Data provenance

The file `data/jfk_wind_2013_01_15.csv` is a frozen 24-row subset from `nycflights13::weather` for JFK Airport on 15 January 2013. The package attributes weather measurements to ASOS, accessed through the Iowa Environmental Mesonet. This is one illustrative day, not a climatological estimate. See the package documentation and cite the `nycflights13` package in any reuse.

## Releases and citations

The original v0.1.0 archive is preserved. Version v0.2.0 accompanies the revised article. Each release should retain its own archived version-specific DOI. `CITATION.cff` provides software citation metadata; cite the corresponding Zenodo version for exact reproducibility. Teaching figures are separate from the publication-layout illustrations.

The five demonstration scripts and their inline assertions were successfully executed in R for v0.2.0. Run the separate validation suite above to reproduce the targeted checks.

## License

MIT applies to the original code in this repository. The included data derive from an external R dataset and should retain source attribution; the MIT license does not claim ownership of that underlying data.
