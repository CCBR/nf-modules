#!/usr/bin/env Rscript

parser <- argparse::ArgumentParser(
  description = "Create a MOSuite dataset from sample metadata and counts",
  allow_abbrev = FALSE
)
parser$add_argument(
  "--samplesheet",
  required = TRUE,
  help = "Sample metadata table"
)
parser$add_argument("--counts", required = TRUE, help = "Raw counts table")
parser$add_argument("--count_type", nargs = "?", default = "raw")
parser$add_argument("--delim", nargs = "?")
parser$add_argument("--sample_id_colname", nargs = "?")
parser$add_argument("--feature_id_colname", nargs = "?")
parser$add_argument("--prefix", nargs = "?", default = "moo")
# argparse embeds each argument in a single-quoted Python string.
argv <- encodeString(commandArgs(trailingOnly = TRUE), quote = "'")
r_args <- parser$parse_args(substr(argv, 2L, nchar(argv) - 1L))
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
