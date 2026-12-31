
#' Title
#'
#' @param study_id The desired BEACON study id to load
#' @param what The type of file information desired. se = summarized experiment, expr = expression matrix, meta = clinical meta information
#'
#' @return 
#' if what = SE, a summarized experiment
#' if what = expr: an expressino dataframe
#' if what = meta: a clinical dataframe
#'
#' @details
#' In GSE48075, GSE48276 and GSE70691 the survival event is the wrong way round in the files on Zenodo.
#' It is corrected when they are loaded, with a message. See the README.
#'
#' A summarized experiment holds the samples that are in both the expression and the clinical file.
#'
#' @export
#' 
beacon_load <- function(study_id, what = c("se", "expr", "meta")) {
  what <- match.arg(what)
  
  idx <- beacon_index()
  row <- idx[idx$study_id == study_id, , drop = FALSE]
  if (!nrow(row)) stop("Unknown study_id: ", study_id, "\nUse beacon_studies() to list valid IDs.")
  
  if (what == "expr") return(beacon_read_expr(beacon_download(row$expr_key[1])))
  if (what == "meta") return(beacon_read_meta(beacon_download(row$meta_key[1])))
  
  # what == "se"
  beacon_as_se(
    beacon_read_expr(beacon_download(row$expr_key[1])),
    beacon_read_meta(beacon_download(row$meta_key[1])),
    study_id
  )
}

beacon_read_expr <- function(path) {
  expr_df <- as.data.frame(vroom::vroom(path, delim = "\t", show_col_types = FALSE))
  mat <- as.matrix(expr_df[, -1, drop = FALSE])
  rownames(mat) <- expr_df[[1]]
  mat
}

beacon_read_meta <- function(path) {
  meta <- as.data.frame(vroom::vroom(path, delim = "\t", show_col_types = FALSE))
  beacon_correct_survival(meta, path)
}

# The first clinical column holds the sample names. Some clinical files cover only part of the expression samples.
beacon_as_se <- function(mat, meta, study_id = "") {
  if (!requireNamespace("SummarizedExperiment", quietly = TRUE)) {
    stop("what = \"se\" needs SummarizedExperiment: BiocManager::install(\"SummarizedExperiment\")")
  }
  ids <- as.character(meta[[1]])
  keep <- ids %in% colnames(mat)
  if (!any(keep)) stop("No sample names match between the expression and clinical files of ", study_id)
  left <- ncol(mat) - sum(keep)
  if (left > 0) message("BEACON: ", left, " of ", ncol(mat), " expression samples of ", study_id, " have no clinical data and were left out.")
  
  meta <- meta[keep, , drop = FALSE]
  rownames(meta) <- ids[keep]
  SummarizedExperiment::SummarizedExperiment(
    assays  = list(expr = mat[, ids[keep], drop = FALSE]),
    colData = S4Vectors::DataFrame(meta, check.names = FALSE)
  )
}
