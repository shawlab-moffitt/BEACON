# Clinical files of Zenodo record 15650271 in which the survival event is the wrong way round:
# 1 marks patients who were alive and 0 marks deaths, in OS and in DSS.
# See corrections/survival_events_2026-12-31 for the evidence.
#
# A file is corrected only if its MD5 is listed here. Once a corrected version is on Zenodo its MD5 is
# different, so nothing is swapped twice and this list can stay as it is.
beacon_reversed_survival <- c(
  "GSE48075_Meta_20240515.txt" = "0230e4701a864e86adc6f36bd71b9690",
  "GSE48075_DisTypeMIBC_NodalNo_MetNo_SampSourceunknown_Clinical.txt" = "c3393d6e9efc9824d337a4c9f293491b",
  "GSE48075_DisTypeMIBC_NodalYes_MetNo_SampSourceunknown_Clinical.txt" = "f464da12032244c397c8a0943f586ccc",
  "GSE48276_Meta_20240515.txt" = "2f021249942dcc0d2c20e58413e7999e",
  "GSE48276_DisTypeMIBC_NodalNo_MetNo_SampSourceTURBT_Clinical.txt" = "23256e62e6dcab2c34d53ff5a9e52ab8",
  "GSE70691_Meta_20240515.txt" = "0fb266cdd319b6566f014d386bd35215",
  "GSE70691_DisTypeMIBC_NodalNo_MetNo_SampSourceunknown_Clinical.txt" = "7b0a2a954b335983033ebf7b36802fc2"
)

# Swap 0 and 1 in OS and DSS when the file is one of those above.
# options(BEACON.correct_survival = FALSE) returns the values exactly as they are in the file.
beacon_correct_survival <- function(meta, path, reversed = beacon_reversed_survival) {
  if (!isTRUE(getOption("BEACON.correct_survival", TRUE))) return(meta)
  if (!digest::digest(file = path, algo = "md5") %in% reversed) return(meta)

  cols <- intersect(c("OS", "DSS"), names(meta))
  for (n in cols) meta[[n]] <- 1 - as.numeric(meta[[n]])
  message(
    "BEACON: the survival event (", paste(cols, collapse = ", "), ") in ", basename(path),
    " is the wrong way round on Zenodo and has been corrected. 1 = died, 0 = alive at last follow-up."
  )
  meta
}
