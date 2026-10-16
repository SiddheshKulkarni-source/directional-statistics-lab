# Directional Statistics Lab (v0.1.0)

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
- `R/02_jfk_wind.R`: real JFK wind data, arithmetic-mean coding problem, and circular mean.
- `R/03_von_mises.R`: von Mises densities for different concentrations.
- `R/04_axial_statistics.R`: 180-degree equivalence of axes.
- `R/05_cosine_similarity.R`: unit-vector geometry using illustrative iris measurements (not AI embeddings).
- `R/06_edge_case_tests.R`:  Validation suite

## Data provenance

The file `data/jfk_wind_2013_01_15.csv` is a frozen 24-row subset from `nycflights13::weather` for JFK Airport on 15 January 2013. The package attributes weather measurements to ASOS, accessed through the Iowa Environmental Mesonet. This is one illustrative day, not a climatological estimate. See the package documentation and cite the `nycflights13` package in any reuse.

## Releases and citations

Tag this first tested version as `v0.1.0`. Later improvements should receive new tags; do not replace the archived code of a released version. `CITATION.cff` provides basic software citation metadata. Add the Zenodo DOI after archival.

## License

MIT applies to the original code in this repository. The included data derive from an external R dataset and should retain source attribution; the MIT license does not claim ownership of that underlying data.
