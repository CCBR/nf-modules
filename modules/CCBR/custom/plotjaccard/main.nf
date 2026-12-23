process CUSTOM_PLOTJACCARD {
    label 'process_single'
    container 'nciccbr/ccbr_r_4.3.0:v1'

    input:
    path(jaccards, stageAs: 'jaccards/*')

    output:
    path("jaccard_all.txt"), emit: jaccard
    path("*.png")          , emit: plots
    tuple val("${task.process}"), val('r-base'), eval('R --version 2>&1 | head -n 1 | sed "s/^R version //; s/ .*//"'), topic: versions, emit: versions_r

    when:
    task.ext.when == null || task.ext.when

    script:
    template 'plot_jaccard.sh'

    stub:
    """
    touch jaccard_all.txt jaccard_heatmap_all.png jaccard_pca_all.png
    """
}
