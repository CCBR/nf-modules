import groovy.json.JsonOutput

process MOSUITE_FILTERDIFF {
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
    prefix = task.ext.prefix ?: 'moo_filter_diff'
    if (!(prefix ==~ /[A-Za-z0-9_][A-Za-z0-9_.-]*/)) {
        error "Invalid output prefix: ${prefix}"
    }
    def args = [
        significance_column: 'adjpval',
        significance_cutoff: 0.05,
        change_column: 'logFC',
        change_cutoff: 1,
        filtering_mode: 'any',
        include_estimates: 'FC,logFC,tstat,pval,adjpval',
        round_estimates: true,
        rounding_decimal_for_percent_cells: 0,
        contrast_filter: 'none',
        contrasts: null,
        groups: null,
        groups_filter: 'none',
        label_font_size: 6,
        label_distance: 1,
        y_axis_expansion: 0.08,
        fill_colors: 'steelblue1,whitesmoke',
        pie_chart_in_3d: true,
        bar_width: 0.4,
        draw_bar_border: true,
        plot_type: 'bar',
        plot_titles_fontsize: 12,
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

    include_estimates <- if (stringr::str_detect(${rString(args.include_estimates)}, '^null\$')) { NULL } else { stringr::str_split(${rString(args.include_estimates)}, ',')[[1]] }
    contrasts <- if (stringr::str_detect(${rString(args.contrasts)}, '^null\$')) { NULL } else { stringr::str_split(${rString(args.contrasts)}, ',')[[1]] }
    groups <- if (stringr::str_detect(${rString(args.groups)}, '^null\$')) { NULL } else { stringr::str_split(${rString(args.groups)}, ',')[[1]] }
    fill_colors <- if (stringr::str_detect(${rString(args.fill_colors)}, '^null\$')) { NULL } else { stringr::str_split(${rString(args.fill_colors)}, ',')[[1]] }

    args <- list(
            moo = readr::read_rds(${rString(moo)}),
            feature_id_colname = if (${rString(args.feature_id_colname)} == "null") NULL else ${rString(args.feature_id_colname)},
            significance_column = ${rString(args.significance_column)},
            significance_cutoff = ${rScalar(args.significance_cutoff)},
            change_column = ${rString(args.change_column)},
            change_cutoff = ${rScalar(args.change_cutoff)},
            filtering_mode = ${rString(args.filtering_mode)},
            include_estimates = include_estimates,
            round_estimates = ${rScalar(args.round_estimates)},
            rounding_decimal_for_percent_cells = ${rScalar(args.rounding_decimal_for_percent_cells)},
            contrast_filter = ${rString(args.contrast_filter)},
            contrasts = contrasts,
            groups = groups,
            groups_filter = ${rString(args.groups_filter)},
            label_font_size = ${rScalar(args.label_font_size)},
            label_distance = ${rScalar(args.label_distance)},
            y_axis_expansion = ${rScalar(args.y_axis_expansion)},
            fill_colors = fill_colors,
            pie_chart_in_3d = ${rScalar(args.pie_chart_in_3d)},
            bar_width = ${rScalar(args.bar_width)},
            draw_bar_border = ${rScalar(args.draw_bar_border)},
            plot_type = ${rString(args.plot_type)},
            plot_titles_fontsize = ${rScalar(args.plot_titles_fontsize)}
        )
    moo <- do.call(filter_diff, args)

    readr::write_rds(moo, "${prefix}.rds")
    RSCRIPT
    """

    stub:
    prefix = task.ext.prefix ?: 'moo_filter_diff'
    if (!(prefix ==~ /[A-Za-z0-9_][A-Za-z0-9_.-]*/)) {
        error "Invalid output prefix: ${prefix}"
    }
    """
    touch ${prefix}.rds
    """
}
