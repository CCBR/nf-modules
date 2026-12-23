process MOSUITE_FILTERDIFF {
    tag "$meta.id"
    label 'process_low'
    container 'docker.io/nciccbr/mosuite:v0.5.1'

    input:
    tuple val(meta), path(moo)
    val options

    output:
    tuple val(meta), path("${prefix}.rds"), emit: moo
    tuple val(meta), path("figures/**"), emit: figures, optional: true
    tuple val("${task.process}"), val('mosuite'), eval("Rscript -e 'cat(as.character(packageVersion(\"MOSuite\")))'"), topic: versions, emit: versions_mosuite

    when:
    task.ext.when == null || task.ext.when

    script:
    prefix = task.ext.prefix ?: 'moo_filter_diff'
    if (!(prefix ==~ /[A-Za-z0-9_][A-Za-z0-9_.-]*/)) {
        error "Invalid output prefix: ${prefix}"
    }
    def args = [
        significance_column: 'adjpval',
        significance_cutoff: 0.05,
        change_column: 'logFC',
        change_cutoff: 1,
        filtering_mode: 'any',
        include_estimates: 'FC,logFC,tstat,pval,adjpval',
        round_estimates: true,
        rounding_decimal_for_percent_cells: 0,
        contrast_filter: 'none',
        contrasts: null,
        groups: null,
        groups_filter: 'none',
        label_font_size: 6,
        label_distance: 1,
        y_axis_expansion: 0.08,
        fill_colors: 'steelblue1,whitesmoke',
        pie_chart_in_3d: true,
        bar_width: 0.4,
        draw_bar_border: true,
        plot_type: 'bar',
        plot_titles_fontsize: 12,
        feature_id_colname: null,
    ] + options + (task.ext.args ?: [:])
    def rScalar = { value ->
        if (value != null && !(value instanceof Number) && !(value instanceof Boolean)) {
            error "Expected a number or boolean; got ${value}"
        }
        return value
    }
    [
        'significance_cutoff',
        'change_cutoff',
        'round_estimates',
        'rounding_decimal_for_percent_cells',
        'label_font_size',
        'label_distance',
        'y_axis_expansion',
        'pie_chart_in_3d',
        'bar_width',
        'draw_bar_border',
        'plot_titles_fontsize',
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
    ${template('filter_diff.R').text.indent(4)}
    RSCRIPT
    """

    stub:
    prefix = task.ext.prefix ?: 'moo_filter_diff'
    if (!(prefix ==~ /[A-Za-z0-9_][A-Za-z0-9_.-]*/)) {
        error "Invalid output prefix: ${prefix}"
    }
    """
    touch ${prefix}.rds
    """
}
