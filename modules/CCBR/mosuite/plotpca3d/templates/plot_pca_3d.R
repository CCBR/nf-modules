#!/usr/bin/env Rscript

parser <- argparse::ArgumentParser(
  description = "Plot PCA in three dimensions",
  allow_abbrev = FALSE
)
parser$add_argument(
  "--moo",
  required = TRUE,
  help = "Input MOSuite dataset RDS"
)
parser$add_argument("--count_type", nargs = "?", default = "filt")
parser$add_argument("--sub_count_type", nargs = "?")
parser$add_argument("--feature_id_colname", nargs = "?")
parser$add_argument("--sample_id_colname", nargs = "?")
parser$add_argument("--samples_to_rename", nargs = "?", default = "")
parser$add_argument("--group_colname", nargs = "?", default = "Group")
parser$add_argument("--label_colname", nargs = "?", default = "Label")
parser$add_argument("--principal_components", nargs = "?", default = "1,2,3")
parser$add_argument("--point_size", type = "integer", nargs = "?", default = 8)
parser$add_argument("--label_font_size", type = "integer", nargs = "?", default = 24)
parser$add_argument("--color_values", nargs = "?", default = "#5954d6,#e1562c,#b80058,#00c6f8,#d163e6,#00a76c,#ff9287,#008cf9,#006e00,#796880,#FFA500,#878500")
parser$add_argument("--plot_title", nargs = "?", default = "PCA 3D")
parser$add_argument("--log_transform", type = "logical", nargs = "?", default = FALSE)
parser$add_argument("--log_transform_pseudocount", type = "double", nargs = "?", default = 0.5)
parser$add_argument("--log_transform_base", nargs = "?", default = "ln")
parser$add_argument("--prefix", nargs = "?", default = "pca_3D")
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

sub_count_type <- if (stringr::str_detect(r_string(r_args[["sub_count_type"]]), "^null$")) {
  NULL
} else {
  r_string(r_args[["sub_count_type"]])
}
feature_id_colname <- if (stringr::str_detect(r_string(r_args[["feature_id_colname"]]), "^null$")) {
  NULL
} else {
  r_string(r_args[["feature_id_colname"]])
}
sample_id_colname <- if (stringr::str_detect(r_string(r_args[["sample_id_colname"]]), "^null$")) {
  NULL
} else {
  r_string(r_args[["sample_id_colname"]])
}
samples_to_rename <- if (stringr::str_detect(r_string(r_args[["samples_to_rename"]]), "^null$")) {
  NULL
} else {
  parse_samples_to_rename(r_string(r_args[["samples_to_rename"]]))
}
principal_components <- as.integer(stringr::str_split(r_string(r_args[["principal_components"]]), ",")[[1]])
color_values <- if (stringr::str_detect(r_string(r_args[["color_values"]]), "^null$")) {
  NULL
} else {
  stringr::str_split(r_string(r_args[["color_values"]]), ",")[[1]]
}

moo <- readr::read_rds(r_args[["moo"]])

pca_args <- list(
  moo_counts = moo,
  count_type = r_string(r_args[["count_type"]]),
  sub_count_type = sub_count_type,
  feature_id_colname = feature_id_colname,
  sample_id_colname = sample_id_colname,
  samples_to_rename = samples_to_rename,
  group_colname = r_string(r_args[["group_colname"]]),
  label_colname = if (r_string(r_args[["label_colname"]]) == "null") NULL else r_string(r_args[["label_colname"]]),
  principal_components = principal_components,
  point_size = r_args[["point_size"]],
  label_font_size = r_args[["label_font_size"]],
  color_values = color_values,
  plot_title = r_string(r_args[["plot_title"]]),
  plot_filename = paste0(r_args[["prefix"]], ".html"),
  log_transform = r_args[["log_transform"]],
  log_transform_pseudocount = r_args[["log_transform_pseudocount"]],
  log_transform_base = r_string(r_args[["log_transform_base"]])
)
do.call(plot_pca_3d, pca_args)
