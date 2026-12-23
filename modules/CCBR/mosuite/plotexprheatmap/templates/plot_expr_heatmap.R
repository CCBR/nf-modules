#!/usr/bin/env Rscript

r_args <- jsonlite::read_json(commandArgs(trailingOnly = TRUE)[[1]])
r_string <- function(value) {
  if (is.null(value)) "null" else as.character(value)
}

library(MOSuite)

true <- TRUE
false <- FALSE
null <- NULL

sub_count_type <- if (stringr::str_detect(r_string(r_args[["sub_count_type"]]), "^null$")) {
  NULL
} else {
  r_string(r_args[["sub_count_type"]])
}
label_colname <- if (stringr::str_detect(r_string(r_args[["label_colname"]]), "^null$")) {
  NULL
} else {
  r_string(r_args[["label_colname"]])
}
samples_to_include <- if (stringr::str_detect(r_string(r_args[["samples_to_include"]]), "^null$")) {
  NULL
} else {
  stringr::str_split(r_string(r_args[["samples_to_include"]]), ",")[[1]]
}
color_values <- if (stringr::str_detect(r_string(r_args[["color_values"]]), "^null$")) {
  NULL
} else {
  stringr::str_split(r_string(r_args[["color_values"]]), ",")[[1]]
}
reorder_dendrogram_order <- if (stringr::str_detect(r_string(r_args[["reorder_dendrogram_order"]]), "^null$")) {
  NULL
} else {
  stringr::str_split(r_string(r_args[["reorder_dendrogram_order"]]), ",")[[1]]
}
group_columns <- if (stringr::str_detect(r_string(r_args[["group_columns"]]), "^null$")) {
  NULL
} else {
  stringr::str_split(r_string(r_args[["group_columns"]]), ",")[[1]]
}
assign_color_to_sample_groups <- if (stringr::str_detect(r_string(r_args[["assign_color_to_sample_groups"]]), "^null$")) {
  NULL
} else {
  stringr::str_split(r_string(r_args[["assign_color_to_sample_groups"]]), ",")[[1]]
}
group_colors <- if (stringr::str_detect(r_string(r_args[["group_colors"]]), "^null$")) {
  NULL
} else {
  stringr::str_split(r_string(r_args[["group_colors"]]), ",")[[1]]
}

moo <- readr::read_rds(r_args[["moo"]])
image_width <- r_args[["image_width"]]
image_height <- r_args[["image_height"]]
dpi <- r_args[["dpi"]]
sample_col <- if (r_string(r_args[["sample_id_colname"]]) == "null") NULL else r_string(r_args[["sample_id_colname"]])
plot_moo <- moo
if (!is.null(sample_col)) {
  if (!sample_col %in% names(moo@sample_meta)) {
    stop("Heatmap sample ID column not found: ", sample_col)
  }
  # MOSuite 0.5.1's dataset method uses the first sample metadata column.
  plot_moo@sample_meta <- moo@sample_meta[, c(sample_col, setdiff(names(moo@sample_meta), sample_col)), drop = FALSE]
}

heatmap_args <- list(
  moo_counts = plot_moo,
  count_type = r_string(r_args[["count_type"]]),
  sub_count_type = sub_count_type,
  feature_id_colname = if (r_string(r_args[["feature_id_colname"]]) == "null") NULL else r_string(r_args[["feature_id_colname"]]),
  group_colname = r_string(r_args[["group_colname"]]),
  label_colname = label_colname,
  samples_to_include = samples_to_include,
  color_values = color_values,
  include_all_genes = r_args[["include_all_genes"]],
  filter_top_genes_by_variance = r_args[["filter_top_genes_by_variance"]],
  top_genes_by_variance_to_include = r_args[["top_genes_by_variance_to_include"]],
  specific_genes_to_include_in_heatmap = parse_vector_with_default(r_string(r_args[["specific_genes_to_include_in_heatmap"]]), "None"),
  cluster_genes = r_args[["cluster_genes"]],
  gene_distance_metric = r_string(r_args[["gene_distance_metric"]]),
  gene_clustering_method = r_string(r_args[["gene_clustering_method"]]),
  display_gene_dendrograms = r_args[["display_gene_dendrograms"]],
  display_gene_names = r_args[["display_gene_names"]],
  center_and_rescale_expression = r_args[["center_and_rescale_expression"]],
  cluster_samples = r_args[["cluster_samples"]],
  arrange_sample_columns = r_args[["arrange_sample_columns"]],
  order_by_gene_expression = r_args[["order_by_gene_expression"]],
  gene_to_order_columns = r_string(r_args[["gene_to_order_columns"]]),
  gene_expression_order = r_string(r_args[["gene_expression_order"]]),
  smpl_distance_metric = r_string(r_args[["smpl_distance_metric"]]),
  smpl_clustering_method = r_string(r_args[["smpl_clustering_method"]]),
  display_smpl_dendrograms = r_args[["display_smpl_dendrograms"]],
  reorder_dendrogram = r_args[["reorder_dendrogram"]],
  reorder_dendrogram_order = reorder_dendrogram_order,
  display_sample_names = r_args[["display_sample_names"]],
  group_columns = group_columns,
  assign_group_colors = r_args[["assign_group_colors"]],
  assign_color_to_sample_groups = assign_color_to_sample_groups,
  group_colors = group_colors,
  heatmap_color_scheme = r_string(r_args[["heatmap_color_scheme"]]),
  autoscale_heatmap_color = r_args[["autoscale_heatmap_color"]],
  set_min_heatmap_color = r_args[["set_min_heatmap_color"]],
  set_max_heatmap_color = r_args[["set_max_heatmap_color"]],
  aspect_ratio = r_string(r_args[["aspect_ratio"]]),
  legend_font_size = r_args[["legend_font_size"]],
  gene_name_font_size = r_args[["gene_name_font_size"]],
  sample_name_font_size = r_args[["sample_name_font_size"]],
  display_numbers = r_args[["display_numbers"]],
  print_plots = FALSE,
  save_plots = FALSE
)
heatmap <- do.call(plot_expr_heatmap, heatmap_args)

if (!is.finite(image_width) || image_width <= 0 || !is.finite(image_height) || image_height <= 0) {
  stop("image_width and image_height must be finite values greater than zero")
}
if (!is.finite(dpi) || dpi <= 0 || dpi != floor(dpi)) {
  stop("dpi must be an integer greater than zero")
}
dir.create("figures/heatmap", recursive = TRUE)
grDevices::png(
  "figures/heatmap/expr_heatmap.png",
  width = image_width,
  height = image_height,
  res = dpi,
  units = "in"
)
tryCatch(ComplexHeatmap::draw(heatmap), finally = grDevices::dev.off())
readr::write_rds(moo, paste0(r_args[["prefix"]], ".rds"))
