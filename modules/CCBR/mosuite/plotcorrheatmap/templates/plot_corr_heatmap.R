#!/usr/bin/env Rscript

library(MOSuite)

args <- jsonlite::read_json(commandArgs(trailingOnly = TRUE)[[1]])
moo <- readr::read_rds(args[["moo"]])
sample_col <- args[["sample_id_colname"]]
if (is.null(sample_col) || identical(sample_col, "null")) {
  sample_col <- names(moo@sample_meta)[1]
}
label_col <- args[["label_colname"]]
if (is.null(label_col) || identical(label_col, "null")) {
  label_col <- sample_col
}
feature_col <- args[["feature_id_colname"]]
if (identical(feature_col, "null")) {
  feature_col <- NULL
}
sub_count_type <- args[["sub_count_type"]]
if (identical(sub_count_type, "null")) {
  sub_count_type <- NULL
}

heatmap <- plot_corr_heatmap(
  moo,
  count_type = args[["count_type"]],
  sub_count_type = sub_count_type,
  sample_id_colname = sample_col,
  feature_id_colname = feature_col,
  group_colname = parse_optional_vector(args[["group_colname"]]),
  label_colname = label_col,
  color_values = parse_optional_vector(args[["color_values"]])
)

width <- args[["image_width"]]
height <- args[["image_height"]]
dpi <- args[["dpi"]]
if (!is.finite(width) || width <= 0 || !is.finite(height) || height <= 0) {
  stop("image_width and image_height must be finite values greater than zero")
}
if (!is.finite(dpi) || dpi <= 0 || dpi != floor(dpi)) {
  stop("dpi must be an integer greater than zero")
}
dir.create("figures/correlation", recursive = TRUE)
grDevices::png(
  file.path("figures/correlation", paste0(args[["prefix"]], ".png")),
  width = width,
  height = height,
  res = dpi,
  units = "in"
)
tryCatch(ComplexHeatmap::draw(heatmap), finally = grDevices::dev.off())
