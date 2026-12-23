import groovy.json.JsonOutput

process MOSUITE_PLOTVOLCANOSUMMARY {
    tag "$meta.id"
    label 'process_low'
    container 'docker.io/nciccbr/mosuite:v0.5.1'

    input:
    tuple val(meta), path(moo)
    val options

    output:
    tuple val(meta), path("volcano_summary_data.csv"), emit: data
    tuple val(meta), path("figures/diff/*"), emit: figures
    tuple val("${task.process}"), val('mosuite'), eval("Rscript -e 'cat(as.character(packageVersion(\"MOSuite\")))'"), topic: versions, emit: versions_mosuite

    when:
    task.ext.when == null || task.ext.when

    script:
    prefix = task.ext.prefix ?: 'volcano_summary'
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
        num_features_to_label: 30,
        label_features: false,
        custom_gene_list: '',
        label_significant_features_only: true,
        default_label_color: 'black',
        custom_label_color: 'green3',
        label_font_size: 4,
        draw_connectors: false,
        change_sig_name: 'p-value',
        change_lfc_name: 'log2FC',
        title: 'Volcano Plots',
        title_font_size: 24,
        use_custom_lab: false,
        color_of_signif_threshold_line: 'blue',
        color_of_non_significant_features: 'black',
        color_of_logfold_change_threshold_line: 'red',
        color_of_features_meeting_only_signif_threshold: 'lightgoldenrod2',
        color_for_features_meeting_pvalue_and_foldchange_thresholds: 'red',
        use_default_x_axis_limit: true,
        x_axis_limit: 5,
        use_default_y_axis_limit: true,
        y_axis_limit: 10,
        point_size: 2,
        axis_lab_size: 24,
        axis_tick_lab_size: 16,
        add_deg_columns: 'FC,logFC,tstat,pval,adjpval',
        image_width: 10,
        image_height: 10,
        dpi: 300,
        use_default_grid_layout: true,
        number_of_rows_in_grid_layout: null,
        add_features: false,
        flip_vplot: false,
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
    add_deg_columns <- if (stringr::str_detect(${rString(args.add_deg_columns)}, '^null\$')) { NULL } else { stringr::str_split(${rString(args.add_deg_columns)}, ',')[[1]] }

    moo <- readr::read_rds(${rString(moo)})

    summary_args <- list(
        moo_diff = moo,
        feature_id_colname = feature_id_colname,
        change_colname = change_colname,
        signif_colname = signif_colname,
        signif_threshold = ${rScalar(args.signif_threshold)},
        change_threshold = ${rScalar(args.change_threshold)},
        value_to_sort_the_output_dataset = ${rString(args.value_to_sort_the_output_dataset)},
        num_features_to_label = ${rScalar(args.num_features_to_label)},
        add_features = ${rScalar(args.add_features)},
        label_features = ${rScalar(args.label_features)},
        custom_gene_list = custom_gene_list,
        label_significant_features_only = ${rScalar(args.label_significant_features_only)},
        default_label_color = ${rString(args.default_label_color)},
        custom_label_color = ${rString(args.custom_label_color)},
        label_font_size = ${rScalar(args.label_font_size)},
        draw_connectors = ${rScalar(args.draw_connectors)},
        change_sig_name = ${rString(args.change_sig_name)},
        change_lfc_name = ${rString(args.change_lfc_name)},
        title = ${rString(args.title)},
        title_font_size = ${rScalar(args.title_font_size)},
        use_custom_lab = ${rScalar(args.use_custom_lab)},
        color_of_signif_threshold_line = ${rString(args.color_of_signif_threshold_line)},
        color_of_non_significant_features = ${rString(args.color_of_non_significant_features)},
        color_of_logfold_change_threshold_line = ${rString(args.color_of_logfold_change_threshold_line)},
        color_of_features_meeting_only_signif_threshold = ${rString(args.color_of_features_meeting_only_signif_threshold)},
        color_for_features_meeting_pvalue_and_foldchange_thresholds = ${rString(args.color_for_features_meeting_pvalue_and_foldchange_thresholds)},
        flip_vplot = ${rScalar(args.flip_vplot)},
        use_default_x_axis_limit = ${rScalar(args.use_default_x_axis_limit)},
        x_axis_limit = ${rScalar(args.x_axis_limit)},
        use_default_y_axis_limit = ${rScalar(args.use_default_y_axis_limit)},
        y_axis_limit = ${rScalar(args.y_axis_limit)},
        point_size = ${rScalar(args.point_size)},
        axis_lab_size = ${rScalar(args.axis_lab_size)},
        axis_tick_lab_size = ${rScalar(args.axis_tick_lab_size)},
        add_deg_columns = add_deg_columns,
        image_width = ${rScalar(args.image_width)},
        image_height = ${rScalar(args.image_height)},
        dpi = ${rScalar(args.dpi)},
        use_default_grid_layout = ${rScalar(args.use_default_grid_layout)},
        number_of_rows_in_grid_layout = if (${rString(args.number_of_rows_in_grid_layout)} == "null") NULL else ${rScalar(args.number_of_rows_in_grid_layout)},
        plot_filename = "${prefix}.png"
    )
    summary_dat <- do.call(plot_volcano_summary, summary_args)

    readr::write_csv(summary_dat, "volcano_summary_data.csv")
    RSCRIPT
    """

    stub:
    prefix = task.ext.prefix ?: 'volcano_summary'
    if (!(prefix ==~ /[A-Za-z0-9_][A-Za-z0-9_.-]*/)) {
        error "Invalid output prefix: ${prefix}"
    }
    """
    mkdir -p figures/diff
    touch volcano_summary_data.csv figures/diff/${prefix}.png
    """
}
