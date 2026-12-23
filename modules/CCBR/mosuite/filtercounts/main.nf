import groovy.json.JsonOutput

process MOSUITE_FILTERCOUNTS {
    tag "$meta.id"
    label 'process_low'
    container 'docker.io/nciccbr/mosuite:v0.5.1'

    input:
    tuple val(meta), path(moo)
    val options

    output:
    tuple val(meta), path("${prefix}.rds"), emit: moo
    tuple val(meta), path("figures/**"), emit: figures, optional: true
    tuple val(meta), path("Filtered_Counts.csv"), path("Sample_Metadata.csv"), emit: tables
    tuple val("${task.process}"), val('mosuite'), eval("Rscript -e 'cat(as.character(packageVersion(\"MOSuite\")))'"), topic: versions, emit: versions_mosuite

    when:
    task.ext.when == null || task.ext.when

    script:
    prefix = task.ext.prefix ?: 'moo_filter'
    if (!(prefix ==~ /[A-Za-z0-9_][A-Za-z0-9_.-]*/)) {
        error "Invalid output prefix: ${prefix}"
    }
    def args = [
        group_colname: 'Group',
        label_colname: 'Label',
        minimum_count_value_to_be_considered_nonzero: 8,
        minimum_number_of_samples_with_nonzero_counts_in_total: 2,
        minimum_number_of_samples_with_nonzero_counts_in_a_group: 2,
        use_cpm_counts_to_filter: true,
        use_group_based_filtering: false,
        count_type: 'clean',
        samples_to_include: null,
        samples_to_rename: '',
        colors_for_plots: null,
        interactive_plots: false,
        sample_id_colname: null,
        feature_id_colname: null,
        add_label_to_pca: true,
        principal_component_on_x_axis: 1,
        principal_component_on_y_axis: 2,
        legend_position_for_pca: 'top',
        point_size_for_pca: 5,
        label_font_size: 3,
        label_offset_x_: 2,
        label_offset_y_: 2,
        color_histogram_by_group: true,
        set_min_max_for_x_axis_for_histogram: false,
        minimum_for_x_axis_for_histogram: -1,
        maximum_for_x_axis_for_histogram: 1,
        legend_position_for_histogram: 'top',
        legend_font_size_for_histogram: null,
        number_of_histogram_legend_columns: 6,
        plot_corr_matrix_heatmap: true,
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

    label_colname <- if (stringr::str_detect(${rString(args.label_colname)}, '^null\$')) { NULL } else { ${rString(args.label_colname)} }

    samples_to_include <- if (stringr::str_detect(${rString(args.samples_to_include)}, '^null\$')) { NULL } else { stringr::str_trim(stringr::str_split(${rString(args.samples_to_include)}, ',')[[1]]) }
    samples_to_rename <- if (stringr::str_detect(${rString(args.samples_to_rename)}, '^(null)?\$')) { NULL } else { stringr::str_trim(stringr::str_split(${rString(args.samples_to_rename)}, ',')[[1]]) }
    colors_for_plots <- if (stringr::str_detect(${rString(args.colors_for_plots)}, '^null\$')) { NULL } else { stringr::str_split(${rString(args.colors_for_plots)}, ',')[[1]] }
    args <- list(
        moo = readr::read_rds(${rString(moo)}),
        sample_id_colname = if (${rString(args.sample_id_colname)} == "null") NULL else ${rString(args.sample_id_colname)},
        feature_id_colname = if (${rString(args.feature_id_colname)} == "null") NULL else ${rString(args.feature_id_colname)},
        group_colname = ${rString(args.group_colname)},
        label_colname = label_colname,
        minimum_count_value_to_be_considered_nonzero = ${rScalar(args.minimum_count_value_to_be_considered_nonzero)},
        minimum_number_of_samples_with_nonzero_counts_in_total = ${rScalar(args.minimum_number_of_samples_with_nonzero_counts_in_total)},
        minimum_number_of_samples_with_nonzero_counts_in_a_group = ${rScalar(args.minimum_number_of_samples_with_nonzero_counts_in_a_group)},
        use_cpm_counts_to_filter = ${rScalar(args.use_cpm_counts_to_filter)},
        use_group_based_filtering = ${rScalar(args.use_group_based_filtering)},
        count_type = ${rString(args.count_type)},
        samples_to_include = samples_to_include,
        samples_to_rename = samples_to_rename,
        colors_for_plots = colors_for_plots,
        interactive_plots = ${rScalar(args.interactive_plots)},
        add_label_to_pca = ${rScalar(args.add_label_to_pca)},
        principal_component_on_x_axis = ${rScalar(args.principal_component_on_x_axis)},
        principal_component_on_y_axis = ${rScalar(args.principal_component_on_y_axis)},
        legend_position_for_pca = ${rString(args.legend_position_for_pca)},
        point_size_for_pca = ${rScalar(args.point_size_for_pca)},
        label_font_size = ${rScalar(args.label_font_size)},
        label_offset_x_ = ${rScalar(args.label_offset_x_)},
        label_offset_y_ = ${rScalar(args.label_offset_y_)},
        color_histogram_by_group = ${rScalar(args.color_histogram_by_group)},
        set_min_max_for_x_axis_for_histogram = ${rScalar(args.set_min_max_for_x_axis_for_histogram)},
        minimum_for_x_axis_for_histogram = ${rScalar(args.minimum_for_x_axis_for_histogram)},
        maximum_for_x_axis_for_histogram = ${rScalar(args.maximum_for_x_axis_for_histogram)},
        legend_position_for_histogram = ${rString(args.legend_position_for_histogram)},
        legend_font_size_for_histogram = if (${rString(args.legend_font_size_for_histogram)} == "null") NULL else ${rScalar(args.legend_font_size_for_histogram)},
        number_of_histogram_legend_columns = ${rScalar(args.number_of_histogram_legend_columns)},
        plot_corr_matrix_heatmap = ${rScalar(args.plot_corr_matrix_heatmap)}
    )
    moo <- do.call(filter_counts, args)

    counts <- as.data.frame(extract_counts(moo, "filt"))
    metadata <- as.data.frame(moo@sample_meta)
    sample_col <- if (${rString(args.sample_id_colname)} == "null") names(metadata)[1] else ${rString(args.sample_id_colname)}
    samples <- names(counts)[-1]
    indices <- match(samples, metadata[[sample_col]])
    if (anyNA(indices)) {
        stop("Missing metadata for filtered samples: ", paste(samples[is.na(indices)], collapse = ", "))
    }
    if (names(counts)[1] != "GeneName" && "GeneName" %in% names(counts)) {
        stop("Cannot rename feature IDs to GeneName: that column already exists")
    }
    if (sample_col != "Sample" && "Sample" %in% names(metadata)) {
        stop("Cannot rename sample IDs to Sample: that column already exists")
    }
    names(counts)[1] <- "GeneName"
    metadata <- metadata[indices, c(sample_col, setdiff(names(metadata), sample_col)), drop = FALSE]
    names(metadata)[1] <- "Sample"
    readr::write_csv(counts, "Filtered_Counts.csv")
    readr::write_csv(metadata, "Sample_Metadata.csv")

    readr::write_rds(moo, "${prefix}.rds")
    RSCRIPT
    """

    stub:
    prefix = task.ext.prefix ?: 'moo_filter'
    if (!(prefix ==~ /[A-Za-z0-9_][A-Za-z0-9_.-]*/)) {
        error "Invalid output prefix: ${prefix}"
    }
    """
    touch ${prefix}.rds Filtered_Counts.csv Sample_Metadata.csv
    """
}
