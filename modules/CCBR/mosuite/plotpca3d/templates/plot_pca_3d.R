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
