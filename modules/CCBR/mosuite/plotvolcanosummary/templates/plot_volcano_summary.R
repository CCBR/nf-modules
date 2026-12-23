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

feature_id_colname <- if (stringr::str_detect(r_string(r_args[["feature_id_colname"]]), "^null$")) {
  NULL
} else {
  r_string(r_args[["feature_id_colname"]])
}
change_colname <- if (stringr::str_detect(r_string(r_args[["change_colname"]]), "^null$")) {
  NULL
} else {
  stringr::str_split(r_string(r_args[["change_colname"]]), ",")[[1]]
}
signif_colname <- if (stringr::str_detect(r_string(r_args[["signif_colname"]]), "^null$")) {
  NULL
} else {
  stringr::str_split(r_string(r_args[["signif_colname"]]), ",")[[1]]
}
custom_gene_list <- if (stringr::str_detect(r_string(r_args[["custom_gene_list"]]), "^null$")) {
  ""
} else {
  r_string(r_args[["custom_gene_list"]])
}
add_deg_columns <- if (stringr::str_detect(r_string(r_args[["add_deg_columns"]]), "^null$")) {
  NULL
} else {
  stringr::str_split(r_string(r_args[["add_deg_columns"]]), ",")[[1]]
}

moo <- readr::read_rds(r_args[["moo"]])

summary_args <- list(
  moo_diff = moo,
  feature_id_colname = feature_id_colname,
  change_colname = change_colname,
  signif_colname = signif_colname,
  signif_threshold = r_args[["signif_threshold"]],
  change_threshold = r_args[["change_threshold"]],
  value_to_sort_the_output_dataset = r_string(r_args[["value_to_sort_the_output_dataset"]]),
  num_features_to_label = r_args[["num_features_to_label"]],
  add_features = r_args[["add_features"]],
  label_features = r_args[["label_features"]],
  custom_gene_list = custom_gene_list,
  label_significant_features_only = r_args[["label_significant_features_only"]],
  default_label_color = r_string(r_args[["default_label_color"]]),
  custom_label_color = r_string(r_args[["custom_label_color"]]),
  label_font_size = r_args[["label_font_size"]],
  draw_connectors = r_args[["draw_connectors"]],
  change_sig_name = r_string(r_args[["change_sig_name"]]),
  change_lfc_name = r_string(r_args[["change_lfc_name"]]),
  title = r_string(r_args[["title"]]),
  title_font_size = r_args[["title_font_size"]],
  use_custom_lab = r_args[["use_custom_lab"]],
  color_of_signif_threshold_line = r_string(r_args[["color_of_signif_threshold_line"]]),
  color_of_non_significant_features = r_string(r_args[["color_of_non_significant_features"]]),
  color_of_logfold_change_threshold_line = r_string(r_args[["color_of_logfold_change_threshold_line"]]),
  color_of_features_meeting_only_signif_threshold = r_string(r_args[["color_of_features_meeting_only_signif_threshold"]]),
  color_for_features_meeting_pvalue_and_foldchange_thresholds = r_string(r_args[["color_for_features_meeting_pvalue_and_foldchange_thresholds"]]),
  flip_vplot = r_args[["flip_vplot"]],
  use_default_x_axis_limit = r_args[["use_default_x_axis_limit"]],
  x_axis_limit = r_args[["x_axis_limit"]],
  use_default_y_axis_limit = r_args[["use_default_y_axis_limit"]],
  y_axis_limit = r_args[["y_axis_limit"]],
  point_size = r_args[["point_size"]],
  axis_lab_size = r_args[["axis_lab_size"]],
  axis_tick_lab_size = r_args[["axis_tick_lab_size"]],
  add_deg_columns = add_deg_columns,
  image_width = r_args[["image_width"]],
  image_height = r_args[["image_height"]],
  dpi = r_args[["dpi"]],
  use_default_grid_layout = r_args[["use_default_grid_layout"]],
  number_of_rows_in_grid_layout = if (r_string(r_args[["number_of_rows_in_grid_layout"]]) == "null") NULL else r_args[["number_of_rows_in_grid_layout"]],
  plot_filename = paste0(r_args[["prefix"]], ".png")
)
summary_dat <- do.call(plot_volcano_summary, summary_args)

readr::write_csv(summary_dat, "volcano_summary_data.csv")
