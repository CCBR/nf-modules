import groovy.json.JsonOutput

process MOSUITE_PLOTEXPRHEATMAP {
    tag "$meta.id"
    label 'process_low'
    container 'docker.io/nciccbr/mosuite:v0.5.1'

    input:
    tuple val(meta), path(moo)
    val options

    output:
    tuple val(meta), path("${prefix}.rds"), emit: moo
    tuple val(meta), path("figures/heatmap/expr_heatmap.png"), emit: figures
    tuple val("${task.process}"), val('mosuite'), eval("Rscript -e 'cat(as.character(packageVersion(\"MOSuite\")))'"), topic: versions, emit: versions_mosuite

    when:
    task.ext.when == null || task.ext.when

    script:
    prefix = task.ext.prefix ?: 'moo_plot_expr_heatmap'
    if (!(prefix ==~ /[A-Za-z0-9_][A-Za-z0-9_.-]*/)) {
        error "Invalid output prefix: ${prefix}"
    }
    def args = [
        count_type: 'norm',
        sub_count_type: 'voom',
        group_colname: 'Group',
        label_colname: 'Label',
        samples_to_include: null,
        color_values: null,
        include_all_genes: false,
        filter_top_genes_by_variance: true,
        top_genes_by_variance_to_include: 500,
        specific_genes_to_include_in_heatmap: 'None',
        cluster_genes: true,
        gene_distance_metric: 'correlation',
        gene_clustering_method: 'average',
        display_gene_dendrograms: true,
        display_gene_names: false,
        center_and_rescale_expression: true,
        cluster_samples: false,
        arrange_sample_columns: true,
        order_by_gene_expression: false,
        gene_to_order_columns: ' ',
        gene_expression_order: 'low_to_high',
        smpl_distance_metric: 'correlation',
        smpl_clustering_method: 'average',
        display_smpl_dendrograms: true,
        reorder_dendrogram: false,
        reorder_dendrogram_order: null,
        display_sample_names: true,
        group_columns: null,
        assign_group_colors: false,
        assign_color_to_sample_groups: null,
        group_colors: '#5954d6,#e1562c,#b80058,#00c6f8,#d163e6,#00a76c,#ff9287,#008cf9,#006e00,#796880,#FFA500,#878500',
        heatmap_color_scheme: 'Default',
        autoscale_heatmap_color: true,
        set_min_heatmap_color: -2,
        set_max_heatmap_color: 2,
        aspect_ratio: 'Auto',
        legend_font_size: 10,
        gene_name_font_size: 4,
        sample_name_font_size: 8,
        display_numbers: false,
        sample_id_colname: null,
        feature_id_colname: null,
        image_width: 10,
        image_height: 10,
        dpi: 300,
    ] + options + (task.ext.args ?: [:])
    def rString = { value -> JsonOutput.toJson(value == null ? 'null' : value.toString()) }
    def rScalar = { value ->
        if (value != null && !(value instanceof Number) && !(value instanceof Boolean)) {
            error "Expected a number or boolean; got ${value}"
        }
        return value
    }
    """
    Rscript - <<'RSCRIPT'

    library(MOSuite)

    true <- TRUE
    false <- FALSE
    null <- NULL

    sub_count_type <- if (stringr::str_detect(${rString(args.sub_count_type)}, '^null\$')) { NULL } else { ${rString(args.sub_count_type)} }
    label_colname <- if (stringr::str_detect(${rString(args.label_colname)}, '^null\$')) { NULL } else { ${rString(args.label_colname)} }
    samples_to_include <- if (stringr::str_detect(${rString(args.samples_to_include)}, '^null\$')) { NULL } else { stringr::str_split(${rString(args.samples_to_include)}, ',')[[1]] }
    color_values <- if (stringr::str_detect(${rString(args.color_values)}, '^null\$')) { NULL } else { stringr::str_split(${rString(args.color_values)}, ',')[[1]] }
    reorder_dendrogram_order <- if (stringr::str_detect(${rString(args.reorder_dendrogram_order)}, '^null\$')) { NULL } else { stringr::str_split(${rString(args.reorder_dendrogram_order)}, ',')[[1]] }
    group_columns <- if (stringr::str_detect(${rString(args.group_columns)}, '^null\$')) { NULL } else { stringr::str_split(${rString(args.group_columns)}, ',')[[1]] }
    assign_color_to_sample_groups <- if (stringr::str_detect(${rString(args.assign_color_to_sample_groups)}, '^null\$')) { NULL } else { stringr::str_split(${rString(args.assign_color_to_sample_groups)}, ',')[[1]] }
    group_colors <- if (stringr::str_detect(${rString(args.group_colors)}, '^null\$')) { NULL } else { stringr::str_split(${rString(args.group_colors)}, ',')[[1]] }

    moo <- readr::read_rds(${rString(moo)})
    image_width <- ${rScalar(args.image_width)}
    image_height <- ${rScalar(args.image_height)}
    dpi <- ${rScalar(args.dpi)}
    sample_col <- if (${rString(args.sample_id_colname)} == "null") NULL else ${rString(args.sample_id_colname)}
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
        count_type = ${rString(args.count_type)},
        sub_count_type = sub_count_type,
        feature_id_colname = if (${rString(args.feature_id_colname)} == "null") NULL else ${rString(args.feature_id_colname)},
        group_colname = ${rString(args.group_colname)},
        label_colname = label_colname,
        samples_to_include = samples_to_include,
        color_values = color_values,
        include_all_genes = ${rScalar(args.include_all_genes)},
        filter_top_genes_by_variance = ${rScalar(args.filter_top_genes_by_variance)},
        top_genes_by_variance_to_include = ${rScalar(args.top_genes_by_variance_to_include)},
        specific_genes_to_include_in_heatmap = parse_vector_with_default(${rString(args.specific_genes_to_include_in_heatmap)}, "None"),
        cluster_genes = ${rScalar(args.cluster_genes)},
        gene_distance_metric = ${rString(args.gene_distance_metric)},
        gene_clustering_method = ${rString(args.gene_clustering_method)},
        display_gene_dendrograms = ${rScalar(args.display_gene_dendrograms)},
        display_gene_names = ${rScalar(args.display_gene_names)},
        center_and_rescale_expression = ${rScalar(args.center_and_rescale_expression)},
        cluster_samples = ${rScalar(args.cluster_samples)},
        arrange_sample_columns = ${rScalar(args.arrange_sample_columns)},
        order_by_gene_expression = ${rScalar(args.order_by_gene_expression)},
        gene_to_order_columns = ${rString(args.gene_to_order_columns)},
        gene_expression_order = ${rString(args.gene_expression_order)},
        smpl_distance_metric = ${rString(args.smpl_distance_metric)},
        smpl_clustering_method = ${rString(args.smpl_clustering_method)},
        display_smpl_dendrograms = ${rScalar(args.display_smpl_dendrograms)},
        reorder_dendrogram = ${rScalar(args.reorder_dendrogram)},
        reorder_dendrogram_order = reorder_dendrogram_order,
        display_sample_names = ${rScalar(args.display_sample_names)},
        group_columns = group_columns,
        assign_group_colors = ${rScalar(args.assign_group_colors)},
        assign_color_to_sample_groups = assign_color_to_sample_groups,
        group_colors = group_colors,
        heatmap_color_scheme = ${rString(args.heatmap_color_scheme)},
        autoscale_heatmap_color = ${rScalar(args.autoscale_heatmap_color)},
        set_min_heatmap_color = ${rScalar(args.set_min_heatmap_color)},
        set_max_heatmap_color = ${rScalar(args.set_max_heatmap_color)},
        aspect_ratio = ${rString(args.aspect_ratio)},
        legend_font_size = ${rScalar(args.legend_font_size)},
        gene_name_font_size = ${rScalar(args.gene_name_font_size)},
        sample_name_font_size = ${rScalar(args.sample_name_font_size)},
        display_numbers = ${rScalar(args.display_numbers)},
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
    readr::write_rds(moo, "${prefix}.rds")
    RSCRIPT
    """

    stub:
    prefix = task.ext.prefix ?: 'moo_plot_expr_heatmap'
    if (!(prefix ==~ /[A-Za-z0-9_][A-Za-z0-9_.-]*/)) {
        error "Invalid output prefix: ${prefix}"
    }
    """
    mkdir -p figures/heatmap
    touch ${prefix}.rds figures/heatmap/expr_heatmap.png
    """
}
