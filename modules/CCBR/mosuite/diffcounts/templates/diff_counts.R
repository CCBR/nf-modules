#!/usr/bin/env Rscript

r_args <- jsonlite::read_json(commandArgs(trailingOnly = TRUE)[[1]])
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
