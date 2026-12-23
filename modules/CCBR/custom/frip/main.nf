process CUSTOM_FRIP {
    tag "${meta.id}.${peak_tool}"
    label 'process_single'
    container 'nciccbr/ccbr_frip:v1'

    input:
    tuple val(meta), path(bam), path(bai), path(peaks), val(peak_tool)
    path(chrom_sizes)

    output:
    tuple val(meta), path("*.FRiP.txt"), emit: frip
    tuple val("${task.process}"), val('python'), eval('python3 --version 2>&1 | sed "s/^Python //"'), topic: versions, emit: versions_python
    tuple val("${task.process}"), val('pybedtools'), eval('python3 -c "import pybedtools; print(pybedtools.__version__)"'), topic: versions, emit: versions_pybedtools

    when:
    task.ext.when == null || task.ext.when

    script:
    prefix = task.ext.prefix ?: "${meta.id}_${peak_tool}"
    template 'frip.sh'

    stub:
    def prefix = task.ext.prefix ?: "${meta.id}_${peak_tool}"
    """
    touch ${prefix}.FRiP.txt
    """
}
