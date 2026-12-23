#!/usr/bin/env Rscript

r_args <- jsonlite::read_json(commandArgs(trailingOnly = TRUE)[[1]])
r_string <- function(value) {
  if (is.null(value)) "null" else as.character(value)
}

library(MOSuite)
delim <- if (r_string(r_args[["delim"]]) == "null") NULL else r_string(r_args[["delim"]])
sample_id_colname <- if (r_string(r_args[["sample_id_colname"]]) == "null") NULL else r_string(r_args[["sample_id_colname"]])
feature_id_colname <- if (r_string(r_args[["feature_id_colname"]]) == "null") NULL else r_string(r_args[["feature_id_colname"]])
args <- list(
  sample_meta_filepath = r_args[["samplesheet"]],
  feature_counts_filepath = r_args[["counts"]],
  count_type = r_string(r_args[["count_type"]]),
  delim = delim,
  sample_id_colname = sample_id_colname,
  feature_id_colname = feature_id_colname
)
moo <- do.call(create_multiOmicDataSet_from_files, args)
readr::write_rds(moo, paste0(r_args[["prefix"]], ".rds"))
