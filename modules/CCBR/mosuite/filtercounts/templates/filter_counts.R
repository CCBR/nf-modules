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
colors_for_plots <- if (stringr::str_detect(r_string(r_args[["colors_for_plots"]]), "^null$")) {
  NULL
} else {
  stringr::str_split(r_string(r_args[["colors_for_plots"]]), ",")[[1]]
}
args <- list(
  moo = readr::read_rds(r_args[["moo"]]),
  sample_id_colname = if (r_string(r_args[["sample_id_colname"]]) == "null") NULL else r_string(r_args[["sample_id_colname"]]),
  feature_id_colname = if (r_string(r_args[["feature_id_colname"]]) == "null") NULL else r_string(r_args[["feature_id_colname"]]),
  group_colname = r_string(r_args[["group_colname"]]),
  label_colname = label_colname,
  minimum_count_value_to_be_considered_nonzero = r_args[["minimum_count_value_to_be_considered_nonzero"]],
  minimum_number_of_samples_with_nonzero_counts_in_total = r_args[["minimum_number_of_samples_with_nonzero_counts_in_total"]],
  minimum_number_of_samples_with_nonzero_counts_in_a_group = r_args[["minimum_number_of_samples_with_nonzero_counts_in_a_group"]],
  use_cpm_counts_to_filter = r_args[["use_cpm_counts_to_filter"]],
  use_group_based_filtering = r_args[["use_group_based_filtering"]],
  count_type = r_string(r_args[["count_type"]]),
  samples_to_include = samples_to_include,
  samples_to_rename = samples_to_rename,
  colors_for_plots = colors_for_plots,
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
moo <- do.call(filter_counts, args)

counts <- as.data.frame(extract_counts(moo, "filt"))
metadata <- as.data.frame(moo@sample_meta)
sample_col <- if (r_string(r_args[["sample_id_colname"]]) == "null") names(metadata)[1] else r_string(r_args[["sample_id_colname"]])
samples <- names(counts)[-1]
indices <- match(samples, metadata[[sample_col]])
if (anyNA(indices)) {
  stop("Missing metadata for filtered samples: ", paste(samples[is.na(indices)], collapse = ", "))
}
if (names(counts)[1] != "GeneName" && "GeneName" %in% names(counts)) {
  stop("Cannot rename feature IDs to GeneName: that column already exists")
}
if (sample_col != "Sample" && "Sample" %in% names(metadata)) {
  stop("Cannot rename sample IDs to Sample: that column already exists")
}
names(counts)[1] <- "GeneName"
metadata <- metadata[indices, c(sample_col, setdiff(names(metadata), sample_col)), drop = FALSE]
names(metadata)[1] <- "Sample"
readr::write_csv(counts, "Filtered_Counts.csv")
readr::write_csv(metadata, "Sample_Metadata.csv")

readr::write_rds(moo, paste0(r_args[["prefix"]], ".rds"))
