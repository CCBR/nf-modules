#!/usr/bin/env Rscript

parser <- argparse::ArgumentParser(
  description = "Plot PCA in two dimensions",
  allow_abbrev = FALSE
)
parser$add_argument(
  "--moo",
  required = TRUE,
  help = "Input MOSuite dataset RDS"
)
parser$add_argument("--count_type", nargs = "?", default = "filt")
parser$add_argument("--sub_count_type", nargs = "?")
parser$add_argument("--sample_id_colname", nargs = "?")
parser$add_argument("--feature_id_colname", nargs = "?")
parser$add_argument("--group_colname", nargs = "?", default = "Group")
parser$add_argument("--label_colname", nargs = "?", default = "Label")
parser$add_argument("--samples_to_rename", nargs = "?", default = "")
parser$add_argument("--color_values", nargs = "?", default = "#5954d6,#e1562c,#b80058,#00c6f8,#d163e6,#00a76c,#ff9287,#008cf9,#006e00,#796880,#FFA500,#878500")
parser$add_argument("--principal_components", nargs = "?", default = "1,2")
parser$add_argument("--legend_position", nargs = "?", default = "top")
parser$add_argument("--point_size", type = "double", nargs = "?", default = 3)
parser$add_argument("--legend_font_size", type = "double", nargs = "?")
parser$add_argument("--label_font_size", type = "double", nargs = "?", default = 3)
parser$add_argument("--label_offset_x_", type = "double", nargs = "?", default = 2)
parser$add_argument("--label_offset_y_", type = "double", nargs = "?", default = 2)
parser$add_argument("--log_transform", type = "logical", nargs = "?", default = FALSE)
parser$add_argument("--interactive_plots", type = "logical", nargs = "?", default = FALSE)
parser$add_argument("--log_transform_pseudocount", type = "double", nargs = "?", default = 0.5)
parser$add_argument("--log_transform_base", nargs = "?", default = "ln")
parser$add_argument("--prefix", nargs = "?", default = "pca_2D")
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
sample_id_colname <- if (stringr::str_detect(r_string(r_args[["sample_id_colname"]]), "^null$")) {
  NULL
} else {
  r_string(r_args[["sample_id_colname"]])
}
feature_id_colname <- if (stringr::str_detect(r_string(r_args[["feature_id_colname"]]), "^null$")) {
  NULL
} else {
  r_string(r_args[["feature_id_colname"]])
}
label_colname <- if (stringr::str_detect(r_string(r_args[["label_colname"]]), "^null$")) {
  NULL
} else {
  r_string(r_args[["label_colname"]])
}
# "old:new,old2:new2" -> c("old:new", "old2:new2"), the format rename_samples() expects
samples_to_rename <- if (stringr::str_detect(r_string(r_args[["samples_to_rename"]]), "^(null)?$")) {
  NULL
} else {
  stringr::str_trim(stringr::str_split(r_string(r_args[["samples_to_rename"]]), ",")[[1]])
}
color_values <- if (stringr::str_detect(r_string(r_args[["color_values"]]), "^null$")) {
  NULL
} else {
  stringr::str_split(r_string(r_args[["color_values"]]), ",")[[1]]
}
principal_components <- as.integer(stringr::str_split(r_string(r_args[["principal_components"]]), ",")[[1]])

moo <- readr::read_rds(r_args[["moo"]])

pca_args <- list(
  moo_counts = moo,
  count_type = r_string(r_args[["count_type"]]),
  sub_count_type = sub_count_type,
  sample_id_colname = sample_id_colname,
  feature_id_colname = feature_id_colname,
  group_colname = r_string(r_args[["group_colname"]]),
  label_colname = label_colname,
  samples_to_rename = samples_to_rename,
  color_values = color_values,
  principal_components = principal_components,
  legend_position = r_string(r_args[["legend_position"]]),
  point_size = r_args[["point_size"]],
  legend_font_size = r_args[["legend_font_size"]],
  label_font_size = r_args[["label_font_size"]],
  label_offset_x_ = r_args[["label_offset_x_"]],
  label_offset_y_ = r_args[["label_offset_y_"]],
  interactive_plots = r_args[["interactive_plots"]],
  log_transform = r_args[["log_transform"]],
  log_transform_pseudocount = r_args[["log_transform_pseudocount"]],
  log_transform_base = r_string(r_args[["log_transform_base"]])
)

# always render the static PNG; additionally save the plotly widget as HTML when requested
static_args <- pca_args
static_args$interactive_plots <- FALSE
static_args$plot_filename <- paste0(r_args[["prefix"]], ".png")
do.call(plot_pca_2d, static_args)
if (isTRUE(pca_args$interactive_plots)) {
  interactive_args <- pca_args
  interactive_args$interactive_plots <- TRUE
  interactive_args$plot_filename <- paste0(r_args[["prefix"]], ".html")
  do.call(plot_pca_2d, interactive_args)
}
