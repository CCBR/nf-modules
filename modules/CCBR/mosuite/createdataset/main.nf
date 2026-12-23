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
    def rString = { value -> JsonOutput.toJson(value == null ? 'null' : value.toString()) }
    """
    Rscript - <<'RSCRIPT'

    library(MOSuite)
    delim <- if (${rString(args.delim)} == "null") NULL else ${rString(args.delim)}
    sample_id_colname <- if (${rString(args.sample_id_colname)} == "null") NULL else ${rString(args.sample_id_colname)}
    feature_id_colname <- if (${rString(args.feature_id_colname)} == "null") NULL else ${rString(args.feature_id_colname)}
    args <- list(
        sample_meta_filepath = ${rString(samplesheet)},
        feature_counts_filepath = ${rString(counts)},
        count_type = ${rString(args.count_type)},
        delim = delim,
        sample_id_colname = sample_id_colname,
        feature_id_colname = feature_id_colname
    )
    moo <- do.call(create_multiOmicDataSet_from_files, args)
    readr::write_rds(moo, "${prefix}.rds")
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
