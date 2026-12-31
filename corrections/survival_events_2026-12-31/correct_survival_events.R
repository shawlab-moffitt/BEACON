# Corrects the survival event of three BEACON studies: GSE48075, GSE48276 and GSE70691 (Zenodo record 15650271).
#
# In these files OS and DSS are the wrong way round: 1 marks patients who were alive (censored) and 0 marks deaths.
# This script swaps 0 and 1 in those two columns. Every other byte of each file stays the same.
#
# Run:   Rscript correct_survival_events.R [folder with the originals] [output folder]
# If an original is not in the folder, it is downloaded from Zenodo. Only base R is needed.

args <- commandArgs(TRUE)
from <- if (length(args) > 0) args[1] else "original_files"
to   <- if (length(args) > 1) args[2] else "corrected_files"
dir.create(from, showWarnings = FALSE, recursive = TRUE); dir.create(to, showWarnings = FALSE, recursive = TRUE)

# file name and the MD5 that Zenodo lists for the original
files <- c(
  "GSE48075_Meta_20240515.txt" = "0230e4701a864e86adc6f36bd71b9690",
  "GSE48075_DisTypeMIBC_NodalNo_MetNo_SampSourceunknown_Clinical.txt" = "c3393d6e9efc9824d337a4c9f293491b",
  "GSE48075_DisTypeMIBC_NodalYes_MetNo_SampSourceunknown_Clinical.txt" = "f464da12032244c397c8a0943f586ccc",
  "GSE48276_Meta_20240515.txt" = "2f021249942dcc0d2c20e58413e7999e",
  "GSE48276_DisTypeMIBC_NodalNo_MetNo_SampSourceTURBT_Clinical.txt" = "23256e62e6dcab2c34d53ff5a9e52ab8",
  "GSE70691_Meta_20240515.txt" = "0fb266cdd319b6566f014d386bd35215",
  "GSE70691_DisTypeMIBC_NodalNo_MetNo_SampSourceunknown_Clinical.txt" = "7b0a2a954b335983033ebf7b36802fc2")

md5  <- function(f) unname(tools::md5sum(f))
bare <- function(x) gsub('^"|"$', "", x)
swap <- function(x) ifelse(x == "1", "0", ifelse(x == "0", "1", x))
dead  <- "^(dead|uncensored)"      # how clinical_outcome_JD describes a death
alive <- "^(alive|censored)"       # and a patient who was alive at last follow-up

summary <- changes <- NULL
for (f in names(files)) {
  src <- file.path(from, f); out <- file.path(to, f)
  if (!file.exists(src)) download.file(paste0("https://zenodo.org/api/records/15650271/files/", f, "/content"), src, mode = "wb")
  if (md5(src) != files[[f]]) stop(f, " is not the original from Zenodo. Its MD5 is ", md5(src))

  text  <- rawToChar(readBin(src, "raw", file.size(src)))
  parts <- strsplit(strsplit(text, "\r\n", fixed = TRUE)[[1]], "\t", fixed = TRUE)
  head  <- bare(parts[[1]]); rows <- parts[-1]
  col   <- function(n) vapply(rows, `[`, "", match(n, head))
  id <- bare(col("OrigMetaID_JD")); says <- bare(col("clinical_outcome_JD")); os <- col("OS")

  # safety check: only swap when the file's own description says that the event is the wrong way round
  told <- os %in% c("0", "1") & grepl(paste0(dead, "|", alive), says, ignore.case = TRUE)
  agree <- (os == "1") == grepl(dead, says, ignore.case = TRUE)
  if (mean(!agree[told]) < .8) stop(f, ": the event agrees with the description, so nothing was swapped")

  new <- rows
  for (n in intersect(c("OS", "DSS"), head)) { k <- match(n, head); new <- lapply(new, function(r) { r[k] <- swap(r[k]); r }) }
  body <- paste0(paste(vapply(c(parts[1], new), paste, "", collapse = "\t"), collapse = "\r\n"), "\r\n")
  writeBin(charToRaw(body), out)

  now <- function(n) if (n %in% head) vapply(new, `[`, "", match(n, head)) else rep("NA", length(rows))
  was <- function(n) if (n %in% head) col(n) else rep("NA", length(rows))
  # a patient cannot have died of the disease without having died
  impossible <- function(o, d) sum(o == "0" & d == "1")
  if (impossible(now("OS"), now("DSS")) > 0) stop(f, ": a disease-specific death without a death remains")
  stopifnot(file.size(out) == file.size(src))

  summary <- rbind(summary, data.frame(file = f, patients_with_survival = sum(os != "NA"),
    OS_events_before = sum(os == "1"), OS_events_after = sum(now("OS") == "1"),
    DSS_events_before = if ("DSS" %in% head) sum(was("DSS") == "1") else NA, DSS_events_after = if ("DSS" %in% head) sum(now("DSS") == "1") else NA,
    DSS_death_without_death_before = impossible(os, was("DSS")), DSS_death_without_death_after = impossible(now("OS"), now("DSS")),
    md5_before = md5(src), md5_after = md5(out)))
  if (grepl("_Meta_", f)) { i <- os != "NA"
    changes <- rbind(changes, data.frame(study = sub("_.*", "", f), sample = id, follow_up_days = col("OS.time_Days"), description_in_file = says,
      OS_before = os, OS_after = now("OS"), DSS_before = was("DSS"), DSS_after = now("DSS"),
      check = ifelse(grepl(dead, says, ignore.case = TRUE) & now("OS") == "0", "description says dead, corrected event says alive", ""))[i, ]) }
}
write.csv(summary, "summary_of_changes.csv", row.names = FALSE, na = "")
write.csv(changes, "changes_by_patient.csv", row.names = FALSE)
print(summary[, 1:8]); cat("\nPatients to check by hand:", sum(changes$check != ""), "\n")
