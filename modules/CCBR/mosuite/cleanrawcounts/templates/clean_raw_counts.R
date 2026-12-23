#!/usr/bin/env Rscript

parser <- argparse::ArgumentParser(
  description = "Clean raw counts in a MOSuite dataset",
  allow_abbrev = FALSE
)
parser$add_argument(
  "--moo",
  required = TRUE,
  help = "Input MOSuite dataset RDS"
)
parser$add_argument("--aggregate_rows_with_duplicate_gene_names", type = "logical", nargs = "?", default = TRUE)
parser$add_argument("--cleanup_column_names", type = "logical", nargs = "?", default = TRUE)
parser$add_argument("--split_gene_name", type = "logical", nargs = "?", default = TRUE)
parser$add_argument("--gene_name_column_to_use_for_collapsing_duplicates", nargs = "?", default = "")
parser$add_argument("--count_type", nargs = "?", default = "raw")
parser$add_argument("--samples_to_rename", nargs = "?", default = "")
parser$add_argument("--group_colname", nargs = "?", default = "")
parser$add_argument("--colors_for_plots", nargs = "?")
parser$add_argument("--sample_id_colname", nargs = "?")
parser$add_argument("--feature_id_colname", nargs = "?")
parser$add_argument("--prefix", nargs = "?", default = "moo_clean")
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

samples_to_rename <- if (stringr::str_detect(r_string(r_args[["samples_to_rename"]]), "^(null)?$")) {
  NULL
} else {
  stringr::str_trim(stringr::str_split(r_string(r_args[["samples_to_rename"]]), ",")[[1]])
}
colors_for_plots <- if (stringr::str_detect(r_string(r_args[["colors_for_plots"]]), "^null$")) {
  NULL
} else {
  stringr::str_split(r_string(r_args[["colors_for_plots"]]), ",")[[1]]
}
args <- list(
  moo = readr::read_rds(r_args[["moo"]]),
  sample_id_colname = if (r_string(r_args[["sample_id_colname"]]) == "null") NULL else r_string(r_args[["sample_id_colname"]]),
  feature_id_colname = if (r_string(r_args[["feature_id_colname"]]) == "null") NULL else r_string(r_args[["feature_id_colname"]]),
  aggregate_rows_with_duplicate_gene_names = r_args[["aggregate_rows_with_duplicate_gene_names"]],
  cleanup_column_names = r_args[["cleanup_column_names"]],
  split_gene_name = r_args[["split_gene_name"]],
  gene_name_column_to_use_for_collapsing_duplicates = r_string(r_args[["gene_name_column_to_use_for_collapsing_duplicates"]]),
  count_type = r_string(r_args[["count_type"]]),
  samples_to_rename = samples_to_rename,
  group_colname = r_string(r_args[["group_colname"]]),
  colors_for_plots = colors_for_plots
)
moo <- do.call(clean_raw_counts, args)

readr::write_rds(moo, paste0(r_args[["prefix"]], ".rds"))
