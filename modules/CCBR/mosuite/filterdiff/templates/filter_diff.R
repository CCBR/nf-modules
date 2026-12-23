#!/usr/bin/env Rscript

parser <- argparse::ArgumentParser(
  description = "Filter differential analysis results",
  allow_abbrev = FALSE
)
parser$add_argument(
  "--moo",
  required = TRUE,
  help = "Input MOSuite dataset RDS"
)
parser$add_argument("--significance_column", nargs = "?", default = "adjpval")
parser$add_argument("--significance_cutoff", type = "double", nargs = "?", default = 0.05)
parser$add_argument("--change_column", nargs = "?", default = "logFC")
parser$add_argument("--change_cutoff", type = "double", nargs = "?", default = 1)
parser$add_argument("--filtering_mode", nargs = "?", default = "any")
parser$add_argument("--include_estimates", nargs = "?", default = "FC,logFC,tstat,pval,adjpval")
parser$add_argument("--round_estimates", type = "logical", nargs = "?", default = TRUE)
parser$add_argument("--rounding_decimal_for_percent_cells", type = "integer", nargs = "?", default = 0)
parser$add_argument("--contrast_filter", nargs = "?", default = "none")
parser$add_argument("--contrasts", nargs = "?")
parser$add_argument("--groups", nargs = "?")
parser$add_argument("--groups_filter", nargs = "?", default = "none")
parser$add_argument("--label_font_size", type = "double", nargs = "?", default = 6)
parser$add_argument("--label_distance", type = "double", nargs = "?", default = 1)
parser$add_argument("--y_axis_expansion", type = "double", nargs = "?", default = 0.08)
parser$add_argument("--fill_colors", nargs = "?", default = "steelblue1,whitesmoke")
parser$add_argument("--pie_chart_in_3d", type = "logical", nargs = "?", default = TRUE)
parser$add_argument("--bar_width", type = "double", nargs = "?", default = 0.4)
parser$add_argument("--draw_bar_border", type = "logical", nargs = "?", default = TRUE)
parser$add_argument("--plot_type", nargs = "?", default = "bar")
parser$add_argument("--plot_titles_fontsize", type = "double", nargs = "?", default = 12)
parser$add_argument("--feature_id_colname", nargs = "?")
parser$add_argument("--prefix", nargs = "?", default = "moo_filter_diff")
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

include_estimates <- if (stringr::str_detect(r_string(r_args[["include_estimates"]]), "^null$")) {
  NULL
} else {
  stringr::str_split(r_string(r_args[["include_estimates"]]), ",")[[1]]
}
contrasts <- if (stringr::str_detect(r_string(r_args[["contrasts"]]), "^null$")) {
  NULL
} else {
  stringr::str_split(r_string(r_args[["contrasts"]]), ",")[[1]]
}
groups <- if (stringr::str_detect(r_string(r_args[["groups"]]), "^null$")) {
  NULL
} else {
  stringr::str_split(r_string(r_args[["groups"]]), ",")[[1]]
}
fill_colors <- if (stringr::str_detect(r_string(r_args[["fill_colors"]]), "^null$")) {
  NULL
} else {
  stringr::str_split(r_string(r_args[["fill_colors"]]), ",")[[1]]
}

args <- list(
  moo = readr::read_rds(r_args[["moo"]]),
  feature_id_colname = if (r_string(r_args[["feature_id_colname"]]) == "null") NULL else r_string(r_args[["feature_id_colname"]]),
  significance_column = r_string(r_args[["significance_column"]]),
  significance_cutoff = r_args[["significance_cutoff"]],
  change_column = r_string(r_args[["change_column"]]),
  change_cutoff = r_args[["change_cutoff"]],
  filtering_mode = r_string(r_args[["filtering_mode"]]),
  include_estimates = include_estimates,
  round_estimates = r_args[["round_estimates"]],
  rounding_decimal_for_percent_cells = r_args[["rounding_decimal_for_percent_cells"]],
  contrast_filter = r_string(r_args[["contrast_filter"]]),
  contrasts = contrasts,
  groups = groups,
  groups_filter = r_string(r_args[["groups_filter"]]),
  label_font_size = r_args[["label_font_size"]],
  label_distance = r_args[["label_distance"]],
  y_axis_expansion = r_args[["y_axis_expansion"]],
  fill_colors = fill_colors,
  pie_chart_in_3d = r_args[["pie_chart_in_3d"]],
  bar_width = r_args[["bar_width"]],
  draw_bar_border = r_args[["draw_bar_border"]],
  plot_type = r_string(r_args[["plot_type"]]),
  plot_titles_fontsize = r_args[["plot_titles_fontsize"]]
)
moo <- do.call(filter_diff, args)

readr::write_rds(moo, paste0(r_args[["prefix"]], ".rds"))
