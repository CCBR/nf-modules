import groovy.json.JsonOutput

process MOSUITE_EXPORTPROPERTIES {
    tag "$meta.id"
    label 'process_low'
    container 'docker.io/nciccbr/mosuite:v0.5.1'

    input:
    tuple val(meta), path(moo)

    output:
    tuple val(meta), path("${prefix}"), emit: properties
    tuple val("${task.process}"), val('mosuite'), eval("Rscript -e 'cat(as.character(packageVersion(\"MOSuite\")))'"), topic: versions, emit: versions_mosuite

    when:
    task.ext.when == null || task.ext.when

    script:
    prefix = task.ext.prefix ?: 'moo-properties'
    if (!(prefix ==~ /[A-Za-z0-9_][A-Za-z0-9_.-]*/)) {
        error "Invalid output prefix: ${prefix}"
    }
    def scriptArgs = [
        moo: moo.toString(),
        prefix: prefix,
    ]
    """
    cat <<'MOSUITE_ARGS' > mosuite_args.json
    ${JsonOutput.toJson(scriptArgs)}
    MOSUITE_ARGS

    Rscript - mosuite_args.json <<'RSCRIPT'
    ${template('export_properties.R').text.indent(4)}
    RSCRIPT
    """

    stub:
    prefix = task.ext.prefix ?: 'moo-properties'
    if (!(prefix ==~ /[A-Za-z0-9_][A-Za-z0-9_.-]*/)) {
        error "Invalid output prefix: ${prefix}"
    }
    """
    mkdir -p ${prefix}/counts ${prefix}/analyses
    touch ${prefix}/sample_metadata.csv ${prefix}/feature_annotation.csv ${prefix}/counts/raw_counts.csv
    """
}
