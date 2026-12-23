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
    def rScalar = { value ->
        if (value != null && !(value instanceof Number) && !(value instanceof Boolean)) {
            error "Expected a number or boolean; got ${value}"
        }
        return value
    }
    [
        'venn_force_unique',
        'venn_significant_digits',
        'venn_fill_transparency',
        'venn_font_size_for_category_names',
        'venn_font_size_for_counts',
        'venn_outer_margin',
        'display_empty_intersections',
        'intersection_point_size',
        'intersection_line_width',
        'table_font_size',
        'image_width',
        'image_height',
        'dpi',
    ].each { field -> rScalar(args[field]) }
    def scriptArgs = args + [
        moo: moo.toString(),
        prefix: prefix,
    ]
    def cliArgs = scriptArgs.collect { name, value ->
        value == null ? "--${name}" : "--${name}='${value.toString().replace("'", "'\"'\"'")}'"
    }.join(' ')
    """
    Rscript - ${cliArgs} <<'RSCRIPT'
    ${template('plot_venn_diagram.R').text.indent(4)}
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
