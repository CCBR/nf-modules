process MOSUITE_PLOTCORRHEATMAP {
    tag "$meta.id"
    label 'process_low'

    container 'docker.io/nciccbr/mosuite:v0.5.1'

    input:
    tuple val(meta), path(moo)
    val options

    output:
    tuple val(meta), path("figures/correlation/${prefix}.png"), emit: figures
    tuple val("${task.process}"), val('mosuite'), eval("Rscript -e 'cat(as.character(packageVersion(\"MOSuite\")))'"), topic: versions, emit: versions_mosuite

    when:
    task.ext.when == null || task.ext.when

    script:
    prefix = task.ext.prefix ?: 'corr_heatmap'
    if (!(prefix ==~ /[A-Za-z0-9_][A-Za-z0-9_.-]*/)) {
        error "Invalid output prefix: ${prefix}"
    }
    def args = [
        count_type: 'norm',
        sub_count_type: 'voom',
        sample_id_colname: null,
        feature_id_colname: null,
        group_colname: 'Group',
        label_colname: 'Label',
        color_values: null,
        image_width: 10,
        image_height: 10,
        dpi: 300,
    ] + options + (task.ext.args ?: [:])
    for (field in ['image_width', 'image_height', 'dpi']) {
        if (!(args[field] instanceof Number)) {
            error "${field} must be a number"
        }
    }
    def scriptArgs = args + [moo: moo.toString(), prefix: prefix]
    def cliArgs = scriptArgs.collect { name, value ->
        value == null ? "--${name}" : "--${name}='${value.toString().replace("'", "'\"'\"'")}'"
    }.join(' ')
    """
    Rscript - ${cliArgs} <<'RSCRIPT'
    ${template('plot_corr_heatmap.R').text.indent(4)}
    RSCRIPT
    """

    stub:
    prefix = task.ext.prefix ?: 'corr_heatmap'
    if (!(prefix ==~ /[A-Za-z0-9_][A-Za-z0-9_.-]*/)) {
        error "Invalid output prefix: ${prefix}"
    }
    """
    mkdir -p figures/correlation
    touch figures/correlation/${prefix}.png
    """
}
