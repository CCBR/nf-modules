import groovy.json.JsonOutput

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
    sample_id_colname <- if (stringr::str_detect(${rString(args.sample_id_colname)}, '^null\$')) { NULL } else { ${rString(args.sample_id_colname)} }
    feature_id_colname <- if (stringr::str_detect(${rString(args.feature_id_colname)}, '^null\$')) { NULL } else { ${rString(args.feature_id_colname)} }
    label_colname <- if (stringr::str_detect(${rString(args.label_colname)}, '^null\$')) { NULL } else { ${rString(args.label_colname)} }
    # "old:new,old2:new2" -> c("old:new", "old2:new2"), the format rename_samples() expects
    samples_to_rename <- if (stringr::str_detect(${rString(args.samples_to_rename)}, '^(null)?\$')) { NULL } else { stringr::str_trim(stringr::str_split(${rString(args.samples_to_rename)}, ',')[[1]]) }
    color_values <- if (stringr::str_detect(${rString(args.color_values)}, '^null\$')) { NULL } else { stringr::str_split(${rString(args.color_values)}, ',')[[1]] }
    principal_components <- as.integer(stringr::str_split(${rString(args.principal_components)}, ',')[[1]])

    moo <- readr::read_rds(${rString(moo)})

    pca_args <- list(
        moo_counts = moo,
        count_type = ${rString(args.count_type)},
        sub_count_type = sub_count_type,
        sample_id_colname = sample_id_colname,
        feature_id_colname = feature_id_colname,
        group_colname = ${rString(args.group_colname)},
        label_colname = label_colname,
        samples_to_rename = samples_to_rename,
        color_values = color_values,
        principal_components = principal_components,
        legend_position = ${rString(args.legend_position)},
        point_size = ${rScalar(args.point_size)},
        legend_font_size = ${rScalar(args.legend_font_size)},
        label_font_size = ${rScalar(args.label_font_size)},
        label_offset_x_ = ${rScalar(args.label_offset_x_)},
        label_offset_y_ = ${rScalar(args.label_offset_y_)},
        interactive_plots = ${rScalar(args.interactive_plots)},
        log_transform = ${rScalar(args.log_transform)},
        log_transform_pseudocount = ${rScalar(args.log_transform_pseudocount)},
        log_transform_base = ${rString(args.log_transform_base)}
    )

    # always render the static PNG; additionally save the plotly widget as HTML when requested
    static_args <- pca_args
    static_args\$interactive_plots <- FALSE
    static_args\$plot_filename <- "${prefix}.png"
    do.call(plot_pca_2d, static_args)
    if (isTRUE(pca_args\$interactive_plots)) {
        interactive_args <- pca_args
        interactive_args\$interactive_plots <- TRUE
        interactive_args\$plot_filename <- "${prefix}.html"
        do.call(plot_pca_2d, interactive_args)
    }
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
