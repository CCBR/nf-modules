process MOSUITE_PLOTPCA2D {
    tag "$meta.id"
    label 'process_low'
    container 'docker.io/nciccbr/mosuite:v0.5.1'

    input:
    tuple val(meta), path(moo)
    val options

    output:
    tuple val(meta), path("figures/pca/${prefix}.png"), emit: figures
    tuple val(meta), path("figures/pca/${prefix}.html"), emit: html, optional: true
    tuple val("${task.process}"), val('mosuite'), eval("Rscript -e 'cat(as.character(packageVersion(\"MOSuite\")))'"), topic: versions, emit: versions_mosuite

    when:
    task.ext.when == null || task.ext.when

    script:
    prefix = task.ext.prefix ?: 'pca_2D'
    if (!(prefix ==~ /[A-Za-z0-9_][A-Za-z0-9_.-]*/)) {
        error "Invalid output prefix: ${prefix}"
    }
    def args = [
        count_type: 'filt',
        sub_count_type: null,
        sample_id_colname: null,
        feature_id_colname: null,
        group_colname: 'Group',
        label_colname: 'Label',
        samples_to_rename: '',
        color_values: '#5954d6,#e1562c,#b80058,#00c6f8,#d163e6,#00a76c,#ff9287,#008cf9,#006e00,#796880,#FFA500,#878500',
        principal_components: '1,2',
        legend_position: 'top',
        point_size: 3,
        legend_font_size: null,
        label_font_size: 3,
        label_offset_x_: 2,
        label_offset_y_: 2,
        log_transform: false,
        interactive_plots: false,
        log_transform_pseudocount: 0.5,
        log_transform_base: 'ln',
    ] + options + (task.ext.args ?: [:])
    def rScalar = { value ->
        if (value != null && !(value instanceof Number) && !(value instanceof Boolean)) {
            error "Expected a number or boolean; got ${value}"
        }
        return value
    }
    [
        'point_size',
        'legend_font_size',
        'label_font_size',
        'label_offset_x_',
        'label_offset_y_',
        'interactive_plots',
        'log_transform',
        'log_transform_pseudocount',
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
    ${template('plot_pca_2d.R').text.indent(4)}
    RSCRIPT
    """

    stub:
    prefix = task.ext.prefix ?: 'pca_2D'
    if (!(prefix ==~ /[A-Za-z0-9_][A-Za-z0-9_.-]*/)) {
        error "Invalid output prefix: ${prefix}"
    }
    def args = options + (task.ext.args ?: [:])
    """
    mkdir -p figures/pca
    touch figures/pca/${prefix}.png
    if [ "${args.interactive_plots}" = "true" ]; then
        touch figures/pca/${prefix}.html
    fi
    """
}
