#!/usr/bin/env Rscript

r_args <- jsonlite::read_json(commandArgs(trailingOnly = TRUE)[[1]])
r_string <- function(value) {
  if (is.null(value)) "null" else as.character(value)
}

rlang::global_entrace()
options(moo_save_plots = TRUE)
library(MOSuite)

true <- TRUE
false <- FALSE
null <- NULL

covariates_colnames <- parse_optional_vector(if (r_string(r_args[["covariates_colnames"]]) == "null") NULL else r_string(r_args[["covariates_colnames"]]))
label_colname <- if (stringr::str_detect(r_string(r_args[["label_colname"]]), "^null$")) {
  NULL
} else {
  r_string(r_args[["label_colname"]])
}

samples_to_include <- if (stringr::str_detect(r_string(r_args[["samples_to_include"]]), "^null$")) {
  NULL
} else {
  stringr::str_trim(stringr::str_split(r_string(r_args[["samples_to_include"]]), ",")[[1]])
}
samples_to_rename <- if (stringr::str_detect(r_string(r_args[["samples_to_rename"]]), "^(null)?$")) {
  NULL
} else {
  stringr::str_trim(stringr::str_split(r_string(r_args[["samples_to_rename"]]), ",")[[1]])
}
args <- list(
  moo = readr::read_rds(r_args[["moo"]]),
  sample_id_colname = if (r_string(r_args[["sample_id_colname"]]) == "null") NULL else r_string(r_args[["sample_id_colname"]]),
  feature_id_colname = if (r_string(r_args[["feature_id_colname"]]) == "null") NULL else r_string(r_args[["feature_id_colname"]]),
  covariates_colnames = covariates_colnames,
  batch_colname = r_string(r_args[["batch_colname"]]),
  label_colname = label_colname,
  colors_for_plots = parse_optional_vector(if (r_string(r_args[["colors_for_plots"]]) == "null") NULL else r_string(r_args[["colors_for_plots"]])),
  count_type = r_string(r_args[["count_type"]]),
  sub_count_type = if (r_string(r_args[["sub_count_type"]]) == "null") NULL else r_string(r_args[["sub_count_type"]]),
  samples_to_include = samples_to_include,
  samples_to_rename = samples_to_rename,
  interactive_plots = r_args[["interactive_plots"]],
  add_label_to_pca = r_args[["add_label_to_pca"]],
  principal_component_on_x_axis = r_args[["principal_component_on_x_axis"]],
  principal_component_on_y_axis = r_args[["principal_component_on_y_axis"]],
  legend_position_for_pca = r_string(r_args[["legend_position_for_pca"]]),
  point_size_for_pca = r_args[["point_size_for_pca"]],
  label_font_size = r_args[["label_font_size"]],
  label_offset_x_ = r_args[["label_offset_x_"]],
  label_offset_y_ = r_args[["label_offset_y_"]],
  color_histogram_by_group = r_args[["color_histogram_by_group"]],
  set_min_max_for_x_axis_for_histogram = r_args[["set_min_max_for_x_axis_for_histogram"]],
  minimum_for_x_axis_for_histogram = r_args[["minimum_for_x_axis_for_histogram"]],
  maximum_for_x_axis_for_histogram = r_args[["maximum_for_x_axis_for_histogram"]],
  legend_position_for_histogram = r_string(r_args[["legend_position_for_histogram"]]),
  legend_font_size_for_histogram = if (r_string(r_args[["legend_font_size_for_histogram"]]) == "null") NULL else r_args[["legend_font_size_for_histogram"]],
  number_of_histogram_legend_columns = r_args[["number_of_histogram_legend_columns"]],
  plot_corr_matrix_heatmap = r_args[["plot_corr_matrix_heatmap"]]
)
moo <- do.call(batch_correct_counts, args)

readr::write_rds(moo, paste0(r_args[["prefix"]], ".rds"))
