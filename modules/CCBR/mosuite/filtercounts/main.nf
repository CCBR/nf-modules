process MOSUITE_FILTERCOUNTS {
    tag "$meta.id"
    label 'process_low'
    container 'docker.io/nciccbr/mosuite:v0.5.1'

    input:
    tuple val(meta), path(moo)
    val options

    output:
    tuple val(meta), path("${prefix}.rds"), emit: moo
    tuple val(meta), path("figures/**"), emit: figures, optional: true
    tuple val(meta), path("Filtered_Counts.csv"), path("Sample_Metadata.csv"), emit: tables
    tuple val("${task.process}"), val('mosuite'), eval("Rscript -e 'cat(as.character(packageVersion(\"MOSuite\")))'"), topic: versions, emit: versions_mosuite

    when:
    task.ext.when == null || task.ext.when

    script:
    prefix = task.ext.prefix ?: 'moo_filter'
    if (!(prefix ==~ /[A-Za-z0-9_][A-Za-z0-9_.-]*/)) {
        error "Invalid output prefix: ${prefix}"
    }
    def args = [
        group_colname: 'Group',
        label_colname: 'Label',
        minimum_count_value_to_be_considered_nonzero: 8,
        minimum_number_of_samples_with_nonzero_counts_in_total: 2,
        minimum_number_of_samples_with_nonzero_counts_in_a_group: 2,
        use_cpm_counts_to_filter: true,
        use_group_based_filtering: false,
        count_type: 'clean',
        samples_to_include: null,
        samples_to_rename: '',
        colors_for_plots: null,
        interactive_plots: false,
        sample_id_colname: null,
        feature_id_colname: null,
        add_label_to_pca: true,
        principal_component_on_x_axis: 1,
        principal_component_on_y_axis: 2,
        legend_position_for_pca: 'top',
        point_size_for_pca: 5,
        label_font_size: 3,
        label_offset_x_: 2,
        label_offset_y_: 2,
        color_histogram_by_group: true,
        set_min_max_for_x_axis_for_histogram: false,
        minimum_for_x_axis_for_histogram: -1,
        maximum_for_x_axis_for_histogram: 1,
        legend_position_for_histogram: 'top',
        legend_font_size_for_histogram: null,
        number_of_histogram_legend_columns: 6,
        plot_corr_matrix_heatmap: true,
    ] + options + (task.ext.args ?: [:])
    def rScalar = { value ->
        if (value != null && !(value instanceof Number) && !(value instanceof Boolean)) {
            error "Expected a number or boolean; got ${value}"
        }
        return value
    }
    [
        'minimum_count_value_to_be_considered_nonzero',
        'minimum_number_of_samples_with_nonzero_counts_in_total',
        'minimum_number_of_samples_with_nonzero_counts_in_a_group',
        'use_cpm_counts_to_filter',
        'use_group_based_filtering',
        'interactive_plots',
        'add_label_to_pca',
        'principal_component_on_x_axis',
        'principal_component_on_y_axis',
        'point_size_for_pca',
        'label_font_size',
        'label_offset_x_',
        'label_offset_y_',
        'color_histogram_by_group',
        'set_min_max_for_x_axis_for_histogram',
        'minimum_for_x_axis_for_histogram',
        'maximum_for_x_axis_for_histogram',
        'legend_font_size_for_histogram',
        'number_of_histogram_legend_columns',
        'plot_corr_matrix_heatmap',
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
    ${template('filter_counts.R').text.indent(4)}
    RSCRIPT
    """

    stub:
    prefix = task.ext.prefix ?: 'moo_filter'
    if (!(prefix ==~ /[A-Za-z0-9_][A-Za-z0-9_.-]*/)) {
        error "Invalid output prefix: ${prefix}"
    }
    """
    touch ${prefix}.rds Filtered_Counts.csv Sample_Metadata.csv
    """
}
