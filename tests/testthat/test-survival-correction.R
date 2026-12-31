clinical <- function(os) {
  path <- tempfile(fileext = ".txt")
  write.table(data.frame(OrigMetaID_JD = c("S1", "S2", "S3"), OS = os, DSS = c(1, NA, 0), OS.time_Days = c(10, 20, 30)), path, sep = "\t", row.names = FALSE)
  path
}
md5 <- function(path) digest::digest(file = path, algo = "md5")
read <- function(path) read.delim(path)

test_that("a file on the list is corrected, with missing values kept", {
  path <- clinical(c(1, NA, 0))
  expect_message(meta <- beacon_correct_survival(read(path), path, md5(path)), "wrong way round")
  expect_equal(meta$OS, c(0, NA, 1))
  expect_equal(meta$DSS, c(0, NA, 1))
  expect_equal(meta$OS.time_Days, c(10, 20, 30))
})

test_that("any other file is left alone, even under the same name", {
  path <- clinical(c(0, NA, 1))
  expect_silent(meta <- beacon_correct_survival(read(path), path))
  expect_equal(meta$OS, c(0, NA, 1))
})

test_that("the correction can be turned off", {
  path <- clinical(c(1, NA, 0))
  old <- options(BEACON.correct_survival = FALSE)
  on.exit(options(old))
  expect_equal(beacon_correct_survival(read(path), path, md5(path))$OS, c(1, NA, 0))
})

test_that("every listed file is in the index with the same MD5", {
  idx <- beacon_index()
  at <- match(names(beacon_reversed_survival), idx$meta_key)
  expect_false(anyNA(at))
  # holds for record 15650271. A corrected record has other MD5s, and then nothing is swapped
  skip_if_not(identical(as.integer(BEACON_DEFAULT_RECORD_ID), 15650271L))
  expect_equal(sub("^md5:", "", idx$meta_md5[at]), unname(beacon_reversed_survival))
})

test_that("expression and clinical data are matched by sample name", {
  skip_if_not_installed("SummarizedExperiment")
  mat <- matrix(1:8, 2, dimnames = list(c("g1", "g2"), c("S1", "S2", "S3", "S4")))
  expect_message(se <- beacon_as_se(mat, data.frame(id = c("S3", "S1"), OS = c(1, 0)), "test"), "2 of 4")
  expect_equal(colnames(se), c("S3", "S1"))
  expect_equal(SummarizedExperiment::assay(se)["g1", ], c(S3 = 5, S1 = 1))
  expect_equal(se$OS, c(1, 0))
  expect_error(suppressMessages(beacon_as_se(mat, data.frame(id = "X"), "test")), "No sample names match")
})
