import groovy.json.JsonOutput

process MOSUITE_PLOTPCA3D {
    tag "$meta.id"
    label 'process_low'
    container 'docker.io/nciccbr/mosuite:v0.5.1'

    input:
    tuple val(meta), path(moo)
    val options

    output:
    tuple val(meta), path("figures/pca/${prefix}.html"), emit: figures
    tuple val("${task.process}"), val('mosuite'), eval("Rscript -e 'cat(as.character(packageVersion(\"MOSuite\")))'"), topic: versions, emit: versions_mosuite

    when:
    task.ext.when == null || task.ext.when

    script:
    prefix = task.ext.prefix ?: 'pca_3D'
    if (!(prefix ==~ /[A-Za-z0-9_][A-Za-z0-9_.-]*/)) {
        error "Invalid output prefix: ${prefix}"
    }
    def args = [
        count_type: 'filt',
        sub_count_type: null,
        feature_id_colname: null,
        sample_id_colname: null,
        samples_to_rename: '',
        group_colname: 'Group',
        label_colname: 'Label',
        principal_components: '1,2,3',
        point_size: 8,
        label_font_size: 24,
        color_values: '#5954d6,#e1562c,#b80058,#00c6f8,#d163e6,#00a76c,#ff9287,#008cf9,#006e00,#796880,#FFA500,#878500',
        plot_title: 'PCA 3D',
        log_transform: false,
        log_transform_pseudocount: 0.5,
        log_transform_base: 'ln',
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

    sub_count_type <- if (stringr::str_detect(${rString(args.sub_count_type)}, '^null\$')) { NULL } else { ${rString(args.sub_count_type)} }
    feature_id_colname <- if (stringr::str_detect(${rString(args.feature_id_colname)}, '^null\$')) { NULL } else { ${rString(args.feature_id_colname)} }
    sample_id_colname <- if (stringr::str_detect(${rString(args.sample_id_colname)}, '^null\$')) { NULL } else { ${rString(args.sample_id_colname)} }
    samples_to_rename <- if (stringr::str_detect(${rString(args.samples_to_rename)}, '^null\$')) { NULL } else { parse_samples_to_rename(${rString(args.samples_to_rename)}) }
    principal_components <- as.integer(stringr::str_split(${rString(args.principal_components)}, ',')[[1]])
    color_values <- if (stringr::str_detect(${rString(args.color_values)}, '^null\$')) { NULL } else { stringr::str_split(${rString(args.color_values)}, ',')[[1]] }

    moo <- readr::read_rds(${rString(moo)})

    pca_args <- list(
        moo_counts = moo,
        count_type = ${rString(args.count_type)},
        sub_count_type = sub_count_type,
        feature_id_colname = feature_id_colname,
        sample_id_colname = sample_id_colname,
        samples_to_rename = samples_to_rename,
        group_colname = ${rString(args.group_colname)},
        label_colname = if (${rString(args.label_colname)} == "null") NULL else ${rString(args.label_colname)},
        principal_components = principal_components,
        point_size = ${rScalar(args.point_size)},
        label_font_size = ${rScalar(args.label_font_size)},
        color_values = color_values,
        plot_title = ${rString(args.plot_title)},
        plot_filename = "${prefix}.html",
        log_transform = ${rScalar(args.log_transform)},
        log_transform_pseudocount = ${rScalar(args.log_transform_pseudocount)},
        log_transform_base = ${rString(args.log_transform_base)}
    )
    do.call(plot_pca_3d, pca_args)
    RSCRIPT
    """

    stub:
    prefix = task.ext.prefix ?: 'pca_3D'
    if (!(prefix ==~ /[A-Za-z0-9_][A-Za-z0-9_.-]*/)) {
        error "Invalid output prefix: ${prefix}"
    }
    """
    mkdir -p figures/pca
    touch figures/pca/${prefix}.html
    """
}
