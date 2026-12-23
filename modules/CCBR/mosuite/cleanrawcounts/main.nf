import groovy.json.JsonOutput

process MOSUITE_CLEANRAWCOUNTS {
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
    prefix = task.ext.prefix ?: 'moo_clean'
    if (!(prefix ==~ /[A-Za-z0-9_][A-Za-z0-9_.-]*/)) {
        error "Invalid output prefix: ${prefix}"
    }
    def args = [
        aggregate_rows_with_duplicate_gene_names: true,
        cleanup_column_names: true,
        split_gene_name: true,
        gene_name_column_to_use_for_collapsing_duplicates: '',
        count_type: 'raw',
        samples_to_rename: '',
        group_colname: '',
        colors_for_plots: null,
        sample_id_colname: null,
        feature_id_colname: null,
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

    samples_to_rename <- if (stringr::str_detect(${rString(args.samples_to_rename)}, '^(null)?\$')) { NULL } else { stringr::str_trim(stringr::str_split(${rString(args.samples_to_rename)}, ',')[[1]]) }
    colors_for_plots <- if (stringr::str_detect(${rString(args.colors_for_plots)}, '^null\$')) { NULL } else { stringr::str_split(${rString(args.colors_for_plots)}, ',')[[1]] }
    args <- list(
        moo = readr::read_rds(${rString(moo)}),
        sample_id_colname = if (${rString(args.sample_id_colname)} == "null") NULL else ${rString(args.sample_id_colname)},
        feature_id_colname = if (${rString(args.feature_id_colname)} == "null") NULL else ${rString(args.feature_id_colname)},
        aggregate_rows_with_duplicate_gene_names = ${rScalar(args.aggregate_rows_with_duplicate_gene_names)},
        cleanup_column_names = ${rScalar(args.cleanup_column_names)},
        split_gene_name = ${rScalar(args.split_gene_name)},
        gene_name_column_to_use_for_collapsing_duplicates = ${rString(args.gene_name_column_to_use_for_collapsing_duplicates)},
        count_type = ${rString(args.count_type)},
        samples_to_rename = samples_to_rename,
        group_colname = ${rString(args.group_colname)},
        colors_for_plots = colors_for_plots
    )
    moo <- do.call(clean_raw_counts, args)

    readr::write_rds(moo, "${prefix}.rds")
    RSCRIPT
    """

    stub:
    prefix = task.ext.prefix ?: 'moo_clean'
    if (!(prefix ==~ /[A-Za-z0-9_][A-Za-z0-9_.-]*/)) {
        error "Invalid output prefix: ${prefix}"
    }
    """
    touch ${prefix}.rds
    mkdir -p figures/clean
    touch figures/clean/histogram.png
    """
}
