process MOSUITE_PLOTEXPRHEATMAP {
    tag "$meta.id"
    label 'process_low'
    container 'docker.io/nciccbr/mosuite:v0.5.1'

    input:
    tuple val(meta), path(moo)
    val options

    output:
    tuple val(meta), path("${prefix}.rds"), emit: moo
    tuple val(meta), path("figures/heatmap/expr_heatmap.png"), emit: figures
    tuple val("${task.process}"), val('mosuite'), eval("Rscript -e 'cat(as.character(packageVersion(\"MOSuite\")))'"), topic: versions, emit: versions_mosuite

    when:
    task.ext.when == null || task.ext.when

    script:
    prefix = task.ext.prefix ?: 'moo_plot_expr_heatmap'
    if (!(prefix ==~ /[A-Za-z0-9_][A-Za-z0-9_.-]*/)) {
        error "Invalid output prefix: ${prefix}"
    }
    def args = [
        count_type: 'norm',
        sub_count_type: 'voom',
        group_colname: 'Group',
        label_colname: 'Label',
        samples_to_include: null,
        color_values: null,
        include_all_genes: false,
        filter_top_genes_by_variance: true,
        top_genes_by_variance_to_include: 500,
        specific_genes_to_include_in_heatmap: 'None',
        cluster_genes: true,
        gene_distance_metric: 'correlation',
        gene_clustering_method: 'average',
        display_gene_dendrograms: true,
        display_gene_names: false,
        center_and_rescale_expression: true,
        cluster_samples: false,
        arrange_sample_columns: true,
        order_by_gene_expression: false,
        gene_to_order_columns: ' ',
        gene_expression_order: 'low_to_high',
        smpl_distance_metric: 'correlation',
        smpl_clustering_method: 'average',
        display_smpl_dendrograms: true,
        reorder_dendrogram: false,
        reorder_dendrogram_order: null,
        display_sample_names: true,
        group_columns: null,
        assign_group_colors: false,
        assign_color_to_sample_groups: null,
        group_colors: '#5954d6,#e1562c,#b80058,#00c6f8,#d163e6,#00a76c,#ff9287,#008cf9,#006e00,#796880,#FFA500,#878500',
        heatmap_color_scheme: 'Default',
        autoscale_heatmap_color: true,
        set_min_heatmap_color: -2,
        set_max_heatmap_color: 2,
        aspect_ratio: 'Auto',
        legend_font_size: 10,
        gene_name_font_size: 4,
        sample_name_font_size: 8,
        display_numbers: false,
        sample_id_colname: null,
        feature_id_colname: null,
        image_width: 10,
        image_height: 10,
        dpi: 300,
    ] + options + (task.ext.args ?: [:])
    def rScalar = { value ->
        if (value != null && !(value instanceof Number) && !(value instanceof Boolean)) {
            error "Expected a number or boolean; got ${value}"
        }
        return value
    }
    [
        'image_width',
        'image_height',
        'dpi',
        'include_all_genes',
        'filter_top_genes_by_variance',
        'top_genes_by_variance_to_include',
        'cluster_genes',
        'display_gene_dendrograms',
        'display_gene_names',
        'center_and_rescale_expression',
        'cluster_samples',
        'arrange_sample_columns',
        'order_by_gene_expression',
        'display_smpl_dendrograms',
        'reorder_dendrogram',
        'display_sample_names',
        'assign_group_colors',
        'autoscale_heatmap_color',
        'set_min_heatmap_color',
        'set_max_heatmap_color',
        'legend_font_size',
        'gene_name_font_size',
        'sample_name_font_size',
        'display_numbers',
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
    ${template('plot_expr_heatmap.R').text.indent(4)}
    RSCRIPT
    """

    stub:
    prefix = task.ext.prefix ?: 'moo_plot_expr_heatmap'
    if (!(prefix ==~ /[A-Za-z0-9_][A-Za-z0-9_.-]*/)) {
        error "Invalid output prefix: ${prefix}"
    }
    """
    mkdir -p figures/heatmap
    touch ${prefix}.rds figures/heatmap/expr_heatmap.png
    """
}
