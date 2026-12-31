
# BEACON


The goal of BEACON is to provide users with access to list of curated clinical datasets in bladder cancer

## Survival correction in three studies

In the files on Zenodo (record 15650271), the survival event of **GSE48075, GSE48276 and GSE70691** is the wrong way round: 1 marks patients who were alive and 0 marks deaths. This affects `OS` and `DSS` in the full studies and in their MIBC subsets.

From version 0.0.0.9001 the package corrects this when it loads these studies, and says so. **Analyses that used OS or DSS from these studies in an earlier version, or from the Zenodo files directly, should be repeated.**

| Study | Patients with survival | Deaths in the file | Deaths, corrected |
|---|---|---|---|
| GSE48075 | 73 | 28 | 45 |
| GSE48276 | 73 | 39 | 34 |
| GSE70691 | 27 | 4 | 23 |

The evidence, the change for each patient and corrected files are in [`corrections/survival_events_2026-12-31`](corrections/survival_events_2026-12-31). To get the values as they are in the files, set `options(BEACON.correct_survival = FALSE)`.

## Installation

You can install the development version of BEACON from [GitHub](https://github.com/) with:

``` r
# install.packages("pak")
pak::pak("JDDev3/BEACON")
```
or with: 
```r
#install.packages("remotes")
remotes::install_github("JDDev3/BEACON")
```

## Example

This is a basic example which shows you how to solve a common problem:

``` r
library(BEACON)
## basic example code
```

