#!/usr/bin/env Rscript

parser <- argparse::ArgumentParser(
  description = "Plot the Venn diagram of significant features",
  allow_abbrev = FALSE
)
parser$add_argument(
  "--moo",
  required = TRUE,
  help = "Input MOSuite dataset RDS"
)
parser$add_argument("--feature_id_colname", nargs = "?")
parser$add_argument("--contrasts_colname", nargs = "?", default = "Contrast")
parser$add_argument("--select_contrasts", nargs = "?")
parser$add_argument("--plot_type", nargs = "?", default = "Venn diagram")
parser$add_argument("--intersection_ids", nargs = "?")
parser$add_argument("--venn_force_unique", type = "logical", nargs = "?", default = TRUE)
parser$add_argument("--venn_numbers_format", nargs = "?", default = "raw")
parser$add_argument("--venn_significant_digits", type = "integer", nargs = "?", default = 2)
parser$add_argument("--venn_fill_colors", nargs = "?", default = "darkgoldenrod2,darkolivegreen2,mediumpurple3,darkorange2,lightgreen")
parser$add_argument("--venn_fill_transparency", type = "double", nargs = "?", default = 0.2)
parser$add_argument("--venn_border_colors", nargs = "?", default = "fill colors")
parser$add_argument("--venn_font_size_for_category_names", type = "double", nargs = "?", default = 3)
parser$add_argument("--venn_category_names_distance", nargs = "?")
parser$add_argument("--venn_category_names_position", nargs = "?")
parser$add_argument("--venn_font_size_for_counts", type = "double", nargs = "?", default = 6)
parser$add_argument("--venn_outer_margin", type = "double", nargs = "?", default = 0)
parser$add_argument("--intersections_order", nargs = "?", default = "degree")
parser$add_argument("--display_empty_intersections", type = "logical", nargs = "?", default = FALSE)
parser$add_argument("--intersection_bar_color", nargs = "?", default = "steelblue4")
parser$add_argument("--intersection_point_size", type = "double", nargs = "?", default = 2.2)
parser$add_argument("--intersection_line_width", type = "double", nargs = "?", default = 0.7)
parser$add_argument("--table_font_size", type = "double", nargs = "?", default = 0.7)
parser$add_argument("--table_content", nargs = "?", default = "all intersections")
parser$add_argument("--image_width", type = "integer", nargs = "?", default = 4000)
parser$add_argument("--image_height", type = "integer", nargs = "?", default = 3000)
parser$add_argument("--dpi", type = "integer", nargs = "?", default = 300)
parser$add_argument("--prefix", nargs = "?", default = "venn_diagram")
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
