#!/usr/bin/env Rscript

parser <- argparse::ArgumentParser(
  description = "Run differential count analysis",
  allow_abbrev = FALSE
)
parser$add_argument(
  "--moo",
  required = TRUE,
  help = "Input MOSuite dataset RDS"
)
parser$add_argument("--covariates_colnames", nargs = "?")
parser$add_argument("--contrast_colname", nargs = "?", default = "Group")
parser$add_argument("--contrasts", nargs = "?")
parser$add_argument("--input_in_log_counts", type = "logical", nargs = "?", default = FALSE)
parser$add_argument("--return_mean_and_sd", type = "logical", nargs = "?", default = FALSE)
parser$add_argument("--voom_normalization_method", nargs = "?", default = "quantile")
parser$add_argument("--count_type", nargs = "?", default = "filt")
parser$add_argument("--sub_count_type", nargs = "?")
parser$add_argument("--samples_to_include", nargs = "?")
parser$add_argument("--sample_id_colname", nargs = "?")
parser$add_argument("--feature_id_colname", nargs = "?")
parser$add_argument("--prefix", nargs = "?", default = "moo_diff")
# argparse embeds each argument in a single-quoted Python string.
argv <- encodeString(commandArgs(trailingOnly = TRUE), quote = "'")
r_args <- parser$parse_args(substr(argv, 2L, nchar(argv) - 1L))
r_string <- function(value) {
  if (is.null(value)) "null" else as.character(value)
}

options(moo_save_plots = TRUE)
library(MOSuite)

true <- TRUE
false <- FALSE
null <- NULL

covariates_colnames <- parse_optional_vector(r_string(r_args[["covariates_colnames"]]))
contrasts <- parse_optional_vector(r_string(r_args[["contrasts"]]))

args <- list(
  moo = readr::read_rds(r_args[["moo"]]),
  sample_id_colname = if (r_string(r_args[["sample_id_colname"]]) == "null") NULL else r_string(r_args[["sample_id_colname"]]),
  feature_id_colname = if (r_string(r_args[["feature_id_colname"]]) == "null") NULL else r_string(r_args[["feature_id_colname"]]),
  covariates_colnames = covariates_colnames,
  contrast_colname = r_string(r_args[["contrast_colname"]]),
  contrasts = contrasts,
  input_in_log_counts = r_args[["input_in_log_counts"]],
  return_mean_and_sd = r_args[["return_mean_and_sd"]],
  voom_normalization_method = r_string(r_args[["voom_normalization_method"]]),
  count_type = r_string(r_args[["count_type"]]),
  sub_count_type = if (r_string(r_args[["sub_count_type"]]) == "null") NULL else r_string(r_args[["sub_count_type"]]),
  samples_to_include = if (stringr::str_detect(r_string(r_args[["samples_to_include"]]), "^null$")) {
    NULL
  } else {
    stringr::str_trim(stringr::str_split(r_string(r_args[["samples_to_include"]]), ",")[[1]])
  }
)
moo <- do.call(diff_counts, args)

readr::write_rds(moo, paste0(r_args[["prefix"]], ".rds"))
readr::write_csv(join_dfs_wide(moo@analyses[["diff"]]), "DEG_Analysis.csv")
