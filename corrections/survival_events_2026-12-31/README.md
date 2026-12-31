# Correction of the survival event in three BEACON studies

Date: December 31, 2026
Record: BEACON Resource Batch 1, Zenodo 15650271 (https://doi.org/10.5281/zenodo.15650271)
Studies: GSE48075, GSE48276, GSE70691

## What is wrong

In these studies the overall survival event (`OS`) is the wrong way round. `1` marks patients who were alive at last follow-up and `0` marks deaths. The disease-specific event (`DSS`), present in GSE48075 and GSE48276, is reversed in the same way. Survival times are not affected.

A hazard ratio from the original files has the wrong meaning: deaths are treated as censored and censored patients as deaths.

## What was changed

`0` and `1` were swapped in `OS` and `DSS`. `NA` stays `NA`. Every other byte is identical, so column order, quoting, line ends and file size are the same.

| File | Patients with survival | OS events before | OS events after | DSS events before | DSS events after |
|---|---|---|---|---|---|
| GSE48075_Meta_20240515.txt | 73 | 28 | 45 | 38 | 35 |
| GSE48075, MIBC, node-negative (Clinical.txt) | 42 | 21 | 21 | 27 | 15 |
| GSE48075, MIBC, node-positive (Clinical.txt) | 20 | 5 | 15 | 9 | 11 |
| GSE48276_Meta_20240515.txt | 73 | 39 | 34 | 48 | 25 |
| GSE48276, MIBC, node-negative (Clinical.txt) | 29 | 21 | 8 | 24 | 5 |
| GSE70691_Meta_20240515.txt | 27 | 4 | 23 | none | none |
| GSE70691, MIBC, node-negative (Clinical.txt) | 27 | 4 | 23 | none | none |

In the first split file the number of OS events stays 21 by coincidence: 21 of its 42 patients had died. They are different patients before and after.

The split file `GSE48075_DisTypeNMIBC_NodalNo_MetNo_SampSourceunknown_Clinical.txt` has no survival data (all `NA`), so it needs no change. The expression and parameter files are not affected.

## Evidence

1. **The files contradict themselves.** `clinical_outcome_JD` gives the outcome in words. In GSE48276 (73 of 73 patients) and GSE70691 (27 of 27), "Uncensored" is coded 0 and "Censored" is coded 1. In GSE48075, 37 of the 44 patients described as dead are coded 0, and all 19 described as alive are coded 1.
2. **The original coding is impossible.** 10 patients in GSE48075 and 9 in GSE48276 are coded as dying of bladder cancer without having died. After the correction there are none.
3. **A published table agrees.** Supplementary Table S8 of a separate study (https://assets-eu.researchsquare.com/files/rs-71785/v1/TableS8.pdf) lists 45 deaths (61.6%) for GSE48075. The corrected file has 45 in 73 patients. The original has 28.
4. **Follow-up time fits.** Patients who die usually have shorter follow-up. In the original files, patients marked as deaths were followed for longer than those marked alive: a median of 1,453 against 432 days in GSE48075, 1,406 against 749 in GSE48276, and 7,128 against 2,000 in GSE70691.
5. **Known risk factors now point the right way.** Cox models, one factor at a time:

| Study | Factor | HR with the original coding | HR after correction |
|---|---|---|---|
| GSE48276 | Pathologic stage T3 or T4 | 0.39 (0.20 to 0.76) | 4.95 (1.51 to 16.25) |
| GSE48276 | Positive nodes at surgery | 0.43 (0.22 to 0.86) | 2.05 (0.98 to 4.33) |
| GSE48075 | Pathologic stage T3 or T4 | 0.50 (0.23 to 1.10) | 1.25 (0.65 to 2.40) |
| GSE48075 | Positive nodes at surgery | 0.52 (0.20 to 1.38) | 1.54 (0.83 to 2.87) |

The other BEACON studies that hold both an outcome description and an event (GSE13507, GSE31684, GSE32894, GSE69795) agree with themselves and were not changed. IMvigor210 and BCAN HCRN have no such description, so this check could not be made for them.

## Still to check by hand

**Seven patients in GSE48075** are described as dead, but the corrected event says alive: GSM1167378, GSM1167399, GSM1167422, GSM1167436, GSM1167437, GSM1167454 and GSM1167457. They were coded 1 in the original, like the patients who were alive. They follow the swap here because that gives the published total of 45 deaths. All were followed for more than three years. One possible reason is that the description was updated later than the survival time. They are marked in `changes_by_patient.csv`.

**The GEO records** could not be opened while this was prepared, so the coding was not compared with GEO directly. To check one patient in R:

```r
library(GEOquery)
Meta(getGEO("GSM1167333"))$characteristics_ch1   # GSE48075
Meta(getGEO("GSM1173901"))$characteristics_ch1   # GSE48276
Meta(getGEO("GSM1816524"))$characteristics_ch1   # GSE70691
```

A likely cause is that the GEO field says "censored" or "uncensored" and was turned into 1 and 0 in that order.

## Files in this folder

- `corrected_files/`: the seven corrected files, with their original names
- `correct_survival_events.R`: makes the corrected files from the originals and stops if anything is unexpected. Base R only
- `changes_by_patient.csv`: the event before and after for each of the 173 patients
- `summary_of_changes.csv`: counts and MD5 checksums before and after
- `zenodo_version_note.txt`: text for the new Zenodo version
- `index_for_new_record.csv`: the package index with the seven new checksums, for use once the corrected files are on Zenodo

## In the BEACON package

From version 0.0.0.9001, `beacon_load()` swaps `OS` and `DSS` when it reads one of these seven files. It recognizes them by their MD5 (`R/survival_correction.R`), so corrected files are never swapped back.

## Releasing corrected files on Zenodo

1. On Zenodo, open the record and choose **New version**. Replace the seven files with those in `corrected_files/` and leave the rest. Paste `zenodo_version_note.txt` into the description.
2. Publish the new version. It gets its own record number, and the old version stays available.
3. In the package, set `BEACON_DEFAULT_RECORD_ID` in `R/constants.R` to the new number, and replace `inst/extdata/index.csv` and `extdata/index.csv` with `index_for_new_record.csv`.

From version 0.0.0.9001, the package checks saved files against Zenodo and replaces old ones. People with an earlier version should update the package, or clear their saved files: `unlink(rappdirs::user_cache_dir("BEACON"), recursive = TRUE)`.

Anyone who has already used OS or DSS from these three studies should run those analyses again.
