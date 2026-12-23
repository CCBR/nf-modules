import groovy.json.JsonOutput

process MOSUITE_PLOTVOLCANOENHANCED {
    tag "$meta.id"
    label 'process_low'
    container 'docker.io/nciccbr/mosuite:v0.5.1'

    input:
    tuple val(meta), path(moo)
    val options

    output:
    tuple val(meta), path("figures/diff/*"), emit: figures
    tuple val(meta), path("volcano_enhanced_data.csv"), emit: data
    tuple val("${task.process}"), val('mosuite'), eval("Rscript -e 'cat(as.character(packageVersion(\"MOSuite\")))'"), topic: versions, emit: versions_mosuite

    when:
    task.ext.when == null || task.ext.when

    script:
    prefix = task.ext.prefix ?: 'volcano_enhanced'
    if (!(prefix ==~ /[A-Za-z0-9_][A-Za-z0-9_.-]*/)) {
        error "Invalid output prefix: ${prefix}"
    }
    def args = [
        feature_id_colname: null,
        change_colname: null,
        signif_colname: null,
        signif_threshold: 0.05,
        change_threshold: 1,
        value_to_sort_the_output_dataset: 't-statistic',
        num_features_to_label: 20,
        label_features: false,
        custom_gene_list: '',
        label_significant_features_only: true,
        label_font_size: 5,
        draw_connectors: false,
        change_sig_name: 'p-value',
        change_lfc_name: 'log2FC',
        title: 'Volcano Plots',
        title_font_size: 24,
        use_custom_lab: false,
        use_default_x_axis_limit: true,
        x_axis_limit: 5,
        use_default_y_axis_limit: true,
        y_axis_limit: 10,
        axis_lab_size: 24,
        axis_tick_lab_size: 16,
        point_size: 2,
        default_label_color: 'black',
        custom_label_color: 'black',
        color_of_signif_threshold_line: 'black',
        color_of_non_significant_features: 'grey30',
        color_of_logfold_change_threshold_line: 'forestgreen',
        color_of_features_meeting_only_signif_threshold: 'royalblue',
        color_for_features_meeting_pvalue_and_foldchange_thresholds: 'red2',
        image_width: 10,
        image_height: 10,
        dpi: 300,
        interactive_plots: false,
        use_default_grid_layout: true,
        number_of_rows_in_grid_layout: null,
        scale_image_to_grid: false,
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

    options(moo_save_plots = TRUE)
    library(MOSuite)

    true <- TRUE
    false <- FALSE
    null <- NULL

    feature_id_colname <- if (stringr::str_detect(${rString(args.feature_id_colname)}, '^null\$')) { NULL } else { ${rString(args.feature_id_colname)} }
    change_colname <- if (stringr::str_detect(${rString(args.change_colname)}, '^null\$')) { NULL } else { stringr::str_split(${rString(args.change_colname)}, ',')[[1]] }
    signif_colname <- if (stringr::str_detect(${rString(args.signif_colname)}, '^null\$')) { NULL } else { stringr::str_split(${rString(args.signif_colname)}, ',')[[1]] }
    custom_gene_list <- if (stringr::str_detect(${rString(args.custom_gene_list)}, '^null\$')) { "" } else { ${rString(args.custom_gene_list)} }

    moo <- readr::read_rds(${rString(moo)})

    volcano_args <- list(
        moo_diff = moo,
        feature_id_colname = feature_id_colname,
        change_colname = change_colname,
        signif_colname = signif_colname,
        signif_threshold = ${rScalar(args.signif_threshold)},
        change_threshold = ${rScalar(args.change_threshold)},
        value_to_sort_the_output_dataset = ${rString(args.value_to_sort_the_output_dataset)},
        num_features_to_label = ${rScalar(args.num_features_to_label)},
        label_features = ${rScalar(args.label_features)},
        custom_gene_list = custom_gene_list,
        label_significant_features_only = ${rScalar(args.label_significant_features_only)},
        label_font_size = ${rScalar(args.label_font_size)},
        draw_connectors = ${rScalar(args.draw_connectors)},
        change_sig_name = ${rString(args.change_sig_name)},
        change_lfc_name = ${rString(args.change_lfc_name)},
        title = ${rString(args.title)},
        title_font_size = ${rScalar(args.title_font_size)},
        use_custom_lab = ${rScalar(args.use_custom_lab)},
        use_default_x_axis_limit = ${rScalar(args.use_default_x_axis_limit)},
        x_axis_limit = ${rScalar(args.x_axis_limit)},
        use_default_y_axis_limit = ${rScalar(args.use_default_y_axis_limit)},
        y_axis_limit = ${rScalar(args.y_axis_limit)},
        axis_lab_size = ${rScalar(args.axis_lab_size)},
        axis_tick_lab_size = ${rScalar(args.axis_tick_lab_size)},
        point_size = ${rScalar(args.point_size)},
        default_label_color = ${rString(args.default_label_color)},
        custom_label_color = ${rString(args.custom_label_color)},
        color_of_signif_threshold_line = ${rString(args.color_of_signif_threshold_line)},
        color_of_non_significant_features = ${rString(args.color_of_non_significant_features)},
        color_of_logfold_change_threshold_line = ${rString(args.color_of_logfold_change_threshold_line)},
        color_of_features_meeting_only_signif_threshold = ${rString(args.color_of_features_meeting_only_signif_threshold)},
        color_for_features_meeting_pvalue_and_foldchange_thresholds = ${rString(args.color_for_features_meeting_pvalue_and_foldchange_thresholds)},
        image_width = ${rScalar(args.image_width)},
        image_height = ${rScalar(args.image_height)},
        dpi = ${rScalar(args.dpi)},
        interactive_plots = ${rScalar(args.interactive_plots)},
        plot_filename = "${prefix}.png",
        use_default_grid_layout = ${rScalar(args.use_default_grid_layout)},
        number_of_rows_in_grid_layout = if (${rString(args.number_of_rows_in_grid_layout)} == "null") NULL else ${rScalar(args.number_of_rows_in_grid_layout)},
        scale_image_to_grid = ${rScalar(args.scale_image_to_grid)}
    )
    volcano_dat <- do.call(plot_volcano_enhanced, volcano_args)

    readr::write_csv(volcano_dat, "volcano_enhanced_data.csv")
    RSCRIPT
    """

    stub:
    prefix = task.ext.prefix ?: 'volcano_enhanced'
    if (!(prefix ==~ /[A-Za-z0-9_][A-Za-z0-9_.-]*/)) {
        error "Invalid output prefix: ${prefix}"
    }
    """
    mkdir -p figures/diff
    touch figures/diff/${prefix}.png volcano_enhanced_data.csv
    """
}
