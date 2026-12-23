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
    def rScalar = { value ->
        if (value != null && !(value instanceof Number) && !(value instanceof Boolean)) {
            error "Expected a number or boolean; got ${value}"
        }
        return value
    }
    [
        'signif_threshold',
        'change_threshold',
        'num_features_to_label',
        'add_features',
        'label_features',
        'label_significant_features_only',
        'label_font_size',
        'draw_connectors',
        'title_font_size',
        'use_custom_lab',
        'flip_vplot',
        'use_default_x_axis_limit',
        'x_axis_limit',
        'use_default_y_axis_limit',
        'y_axis_limit',
        'point_size',
        'axis_lab_size',
        'axis_tick_lab_size',
        'image_width',
        'image_height',
        'dpi',
        'use_default_grid_layout',
        'number_of_rows_in_grid_layout',
    ].each { field -> rScalar(args[field]) }
    def scriptArgs = args + [
        moo: moo.toString(),
        prefix: prefix,
    ]
    def cliArgs = scriptArgs.collect { name, value ->
        value == null ? "--${name}" : "--${name}='${value.toString().replace("'", "'\"'\"'")}'"
    }.join(' ')
    """
    Rscript - ${cliArgs} <<'RSCRIPT'
    ${template('plot_volcano_summary.R').text.indent(4)}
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
