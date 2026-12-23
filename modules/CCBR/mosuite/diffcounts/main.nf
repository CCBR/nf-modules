import groovy.json.JsonOutput

process MOSUITE_DIFFCOUNTS {
    tag "$meta.id"
    label 'process_low'
    container 'docker.io/nciccbr/mosuite:v0.5.1'

    input:
    tuple val(meta), path(moo)
    val options

    output:
    tuple val(meta), path("${prefix}.rds"), emit: moo
    tuple val(meta), path("figures/**"), emit: figures, optional: true
    tuple val(meta), path("DEG_Analysis.csv"), emit: table
    tuple val("${task.process}"), val('mosuite'), eval("Rscript -e 'cat(as.character(packageVersion(\"MOSuite\")))'"), topic: versions, emit: versions_mosuite

    when:
    task.ext.when == null || task.ext.when

    script:
    prefix = task.ext.prefix ?: 'moo_diff'
    if (!(prefix ==~ /[A-Za-z0-9_][A-Za-z0-9_.-]*/)) {
        error "Invalid output prefix: ${prefix}"
    }
    def args = [
        covariates_colnames: null,
        contrast_colname: "Group",
        contrasts: null,
        input_in_log_counts: false,
        return_mean_and_sd: false,
        voom_normalization_method: 'quantile',
        count_type: 'filt',
        sub_count_type: null,
        samples_to_include: null,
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

    covariates_colnames <- parse_optional_vector(${rString(args.covariates_colnames)})
    contrasts <- parse_optional_vector(${rString(args.contrasts)})

    args <- list(
            moo = readr::read_rds(${rString(moo)}),
            sample_id_colname = if (${rString(args.sample_id_colname)} == "null") NULL else ${rString(args.sample_id_colname)},
            feature_id_colname = if (${rString(args.feature_id_colname)} == "null") NULL else ${rString(args.feature_id_colname)},
            covariates_colnames = covariates_colnames,
            contrast_colname = ${rString(args.contrast_colname)},
            contrasts = contrasts,
            input_in_log_counts = ${rScalar(args.input_in_log_counts)},
            return_mean_and_sd = ${rScalar(args.return_mean_and_sd)},
            voom_normalization_method = ${rString(args.voom_normalization_method)},
            count_type = ${rString(args.count_type)},
            sub_count_type = if (${rString(args.sub_count_type)} == "null") NULL else ${rString(args.sub_count_type)},
            samples_to_include = if (stringr::str_detect(${rString(args.samples_to_include)}, '^null\$')) { NULL } else { stringr::str_trim(stringr::str_split(${rString(args.samples_to_include)}, ',')[[1]]) }
        )
    moo <- do.call(diff_counts, args)

    readr::write_rds(moo, "${prefix}.rds")
    readr::write_csv(join_dfs_wide(moo@analyses[["diff"]]), "DEG_Analysis.csv")
    RSCRIPT
    """

    stub:
    prefix = task.ext.prefix ?: 'moo_diff'
    if (!(prefix ==~ /[A-Za-z0-9_][A-Za-z0-9_.-]*/)) {
        error "Invalid output prefix: ${prefix}"
    }
    """
    touch ${prefix}.rds DEG_Analysis.csv
    """
}
