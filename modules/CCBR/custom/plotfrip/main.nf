process CUSTOM_PLOTFRIP {
    label 'process_single'
    container 'nciccbr/ccbr_r_4.3.0:v1'

    input:
    path(frips, stageAs: 'frips/*')

    output:
    path("FRiP.txt"), emit: frip
    path("*.png")   , emit: plots
    tuple val("${task.process}"), val('r-base'), eval('R --version 2>&1 | head -n 1 | sed "s/^R version //; s/ .*//"'), topic: versions, emit: versions_r

    when:
    task.ext.when == null || task.ext.when

    script:
    template 'plot_frip.sh'

    stub:
    """
    touch FRiP.txt FRiP_samples.png FRiP_nbasesM.png
    """
}
