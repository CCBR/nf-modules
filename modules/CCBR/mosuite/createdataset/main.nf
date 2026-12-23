import groovy.json.JsonOutput

process MOSUITE_CREATEDATASET {
    tag "$meta.id"
    label 'process_low'
    container 'docker.io/nciccbr/mosuite:v0.5.1'

    input:
    tuple val(meta), path(samplesheet), path(counts)
    val options

    output:
    tuple val(meta), path("${prefix}.rds"), emit: moo
    tuple val("${task.process}"), val('mosuite'), eval("Rscript -e 'cat(as.character(packageVersion(\"MOSuite\")))'"), topic: versions, emit: versions_mosuite

    when:
    task.ext.when == null || task.ext.when

    script:
    prefix = task.ext.prefix ?: 'moo'
    if (!(prefix ==~ /[A-Za-z0-9_][A-Za-z0-9_.-]*/)) {
        error "Invalid output prefix: ${prefix}"
    }
    def args = [
        count_type: 'raw',
        delim: null,
        sample_id_colname: null,
        feature_id_colname: null,
    ] + options + (task.ext.args ?: [:])
    def scriptArgs = args + [
        samplesheet: samplesheet.toString(),
        counts: counts.toString(),
        prefix: prefix,
    ]
    """
    cat <<'MOSUITE_ARGS' > mosuite_args.json
    ${JsonOutput.toJson(scriptArgs)}
    MOSUITE_ARGS

    Rscript - mosuite_args.json <<'RSCRIPT'
    ${template('create_dataset.R').text.indent(4)}
    RSCRIPT
    """

    stub:
    prefix = task.ext.prefix ?: 'moo'
    if (!(prefix ==~ /[A-Za-z0-9_][A-Za-z0-9_.-]*/)) {
        error "Invalid output prefix: ${prefix}"
    }
    """
    touch ${prefix}.rds
    """
}
