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

parse_numeric <- function(x) {
  if (stringr::str_detect(x, "^(null)?$")) {
    NULL
  } else {
    as.numeric(trimws(stringr::str_split(x, ",")[[1]]))
  }
}

feature_id_colname <- if (stringr::str_detect(r_string(r_args[["feature_id_colname"]]), "^null$")) {
  NULL
} else {
  r_string(r_args[["feature_id_colname"]])
}
select_contrasts <- if (stringr::str_detect(r_string(r_args[["select_contrasts"]]), "^(null)?$")) {
  NULL
} else {
  stringr::str_split(r_string(r_args[["select_contrasts"]]), ",")[[1]]
}
venn_fill_colors <- if (stringr::str_detect(r_string(r_args[["venn_fill_colors"]]), "^(null)?$")) {
  NULL
} else {
  stringr::str_split(r_string(r_args[["venn_fill_colors"]]), ",")[[1]]
}
intersection_ids <- parse_numeric(r_string(r_args[["intersection_ids"]]))
venn_category_names_distance <- parse_numeric(r_string(r_args[["venn_category_names_distance"]]))
venn_category_names_position <- parse_numeric(r_string(r_args[["venn_category_names_position"]]))

volcano_summary <- plot_volcano_summary(
  readr::read_rds(r_args[["moo"]]),
  print_plots = FALSE, save_plots = FALSE
)

venn_args <- list(
  moo_diff_summary_dat = volcano_summary,
  feature_id_colname = feature_id_colname,
  contrasts_colname = r_string(r_args[["contrasts_colname"]]),
  select_contrasts = select_contrasts,
  plot_type = r_string(r_args[["plot_type"]]),
  intersection_ids = intersection_ids,
  venn_force_unique = r_args[["venn_force_unique"]],
  venn_numbers_format = r_string(r_args[["venn_numbers_format"]]),
  venn_significant_digits = r_args[["venn_significant_digits"]],
  venn_fill_colors = venn_fill_colors,
  venn_fill_transparency = r_args[["venn_fill_transparency"]],
  venn_border_colors = r_string(r_args[["venn_border_colors"]]),
  venn_font_size_for_category_names = r_args[["venn_font_size_for_category_names"]],
  venn_category_names_distance = venn_category_names_distance,
  venn_category_names_position = venn_category_names_position,
  venn_font_size_for_counts = r_args[["venn_font_size_for_counts"]],
  venn_outer_margin = r_args[["venn_outer_margin"]],
  intersections_order = r_string(r_args[["intersections_order"]]),
  display_empty_intersections = r_args[["display_empty_intersections"]],
  intersection_bar_color = r_string(r_args[["intersection_bar_color"]]),
  intersection_point_size = r_args[["intersection_point_size"]],
  intersection_line_width = r_args[["intersection_line_width"]],
  table_font_size = r_args[["table_font_size"]],
  table_content = r_string(r_args[["table_content"]]),
  image_width = r_args[["image_width"]],
  image_height = r_args[["image_height"]],
  dpi = r_args[["dpi"]],
  plot_filename = paste0(r_args[["prefix"]], ".png")
)
venn_dat <- do.call(plot_venn_diagram, venn_args)

readr::write_csv(venn_dat, "venn_diagram_data.csv")
