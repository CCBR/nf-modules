import groovy.json.JsonOutput

process MOSUITE_PLOTVENNDIAGRAM {
    tag "$meta.id"
    label 'process_low'
    container 'docker.io/nciccbr/mosuite:v0.5.1'

    input:
    tuple val(meta), path(moo)
    val options

    output:
    tuple val(meta), path("venn_diagram_data.csv"), emit: data
    tuple val(meta), path("figures/diff/*"), emit: figures
    tuple val("${task.process}"), val('mosuite'), eval("Rscript -e 'cat(as.character(packageVersion(\"MOSuite\")))'"), topic: versions, emit: versions_mosuite

    when:
    task.ext.when == null || task.ext.when

    script:
    prefix = task.ext.prefix ?: 'venn_diagram'
    if (!(prefix ==~ /[A-Za-z0-9_][A-Za-z0-9_.-]*/)) {
        error "Invalid output prefix: ${prefix}"
    }
    def args = [
        feature_id_colname: null,
        contrasts_colname: 'Contrast',
        select_contrasts: null,
        plot_type: 'Venn diagram',
        intersection_ids: null,
        venn_force_unique: true,
        venn_numbers_format: 'raw',
        venn_significant_digits: 2,
        venn_fill_colors: 'darkgoldenrod2,darkolivegreen2,mediumpurple3,darkorange2,lightgreen',
        venn_fill_transparency: 0.2,
        venn_border_colors: 'fill colors',
        venn_font_size_for_category_names: 3,
        venn_category_names_distance: null,
        venn_category_names_position: null,
        venn_font_size_for_counts: 6,
        venn_outer_margin: 0,
        intersections_order: 'degree',
        display_empty_intersections: false,
        intersection_bar_color: 'steelblue4',
        intersection_point_size: 2.2,
        intersection_line_width: 0.7,
        table_font_size: 0.7,
        table_content: 'all intersections',
        image_width: 4000,
        image_height: 3000,
        dpi: 300,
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

    parse_numeric <- function(x) {
        if (stringr::str_detect(x, '^(null)?\$')) { NULL } else { as.numeric(trimws(stringr::str_split(x, ',')[[1]])) }
    }

    feature_id_colname <- if (stringr::str_detect(${rString(args.feature_id_colname)}, '^null\$')) { NULL } else { ${rString(args.feature_id_colname)} }
    select_contrasts <- if (stringr::str_detect(${rString(args.select_contrasts)}, '^(null)?\$')) { NULL } else { stringr::str_split(${rString(args.select_contrasts)}, ',')[[1]] }
    venn_fill_colors <- if (stringr::str_detect(${rString(args.venn_fill_colors)}, '^(null)?\$')) { NULL } else { stringr::str_split(${rString(args.venn_fill_colors)}, ',')[[1]] }
    intersection_ids <- parse_numeric(${rString(args.intersection_ids)})
    venn_category_names_distance <- parse_numeric(${rString(args.venn_category_names_distance)})
    venn_category_names_position <- parse_numeric(${rString(args.venn_category_names_position)})

    volcano_summary <- plot_volcano_summary(
        readr::read_rds(${rString(moo)}), print_plots = FALSE, save_plots = FALSE
    )

    venn_args <- list(
        moo_diff_summary_dat = volcano_summary,
        feature_id_colname = feature_id_colname,
        contrasts_colname = ${rString(args.contrasts_colname)},
        select_contrasts = select_contrasts,
        plot_type = ${rString(args.plot_type)},
        intersection_ids = intersection_ids,
        venn_force_unique = ${rScalar(args.venn_force_unique)},
        venn_numbers_format = ${rString(args.venn_numbers_format)},
        venn_significant_digits = ${rScalar(args.venn_significant_digits)},
        venn_fill_colors = venn_fill_colors,
        venn_fill_transparency = ${rScalar(args.venn_fill_transparency)},
        venn_border_colors = ${rString(args.venn_border_colors)},
        venn_font_size_for_category_names = ${rScalar(args.venn_font_size_for_category_names)},
        venn_category_names_distance = venn_category_names_distance,
        venn_category_names_position = venn_category_names_position,
        venn_font_size_for_counts = ${rScalar(args.venn_font_size_for_counts)},
        venn_outer_margin = ${rScalar(args.venn_outer_margin)},
        intersections_order = ${rString(args.intersections_order)},
        display_empty_intersections = ${rScalar(args.display_empty_intersections)},
        intersection_bar_color = ${rString(args.intersection_bar_color)},
        intersection_point_size = ${rScalar(args.intersection_point_size)},
        intersection_line_width = ${rScalar(args.intersection_line_width)},
        table_font_size = ${rScalar(args.table_font_size)},
        table_content = ${rString(args.table_content)},
        image_width = ${rScalar(args.image_width)},
        image_height = ${rScalar(args.image_height)},
        dpi = ${rScalar(args.dpi)},
        plot_filename = "${prefix}.png"
    )
    venn_dat <- do.call(plot_venn_diagram, venn_args)

    readr::write_csv(venn_dat, "venn_diagram_data.csv")
    RSCRIPT
    """

    stub:
    prefix = task.ext.prefix ?: 'venn_diagram'
    if (!(prefix ==~ /[A-Za-z0-9_][A-Za-z0-9_.-]*/)) {
        error "Invalid output prefix: ${prefix}"
    }
    """
    mkdir -p figures/diff
    touch venn_diagram_data.csv figures/diff/${prefix}.png
    """
}
