process CUSTOM_JACCARDINDEX {
    tag "${toolA} ${metaA.id} vs. ${toolB} ${metaB.id}"
    label 'process_low'
    container 'nciccbr/ccbr_ubuntu_base_20.04:v6.1'

    input:
    tuple val(metaA), path(peakA, stageAs: 'a/*'), val(toolA), val(metaB), path(peakB, stageAs: 'b/*'), val(toolB)
    path(chrom_sizes)

    output:
    tuple val(metaA), val(metaB), path("jaccard_*.txt"), emit: jaccard
    tuple val("${task.process}"), val('bedtools'), eval('bedtools --version | sed "s/^bedtools v//"'), topic: versions, emit: versions_bedtools

    when:
    task.ext.when == null || task.ext.when

    script:
    // label each peak set with its group if available, otherwise with its sample ID
    def labelA = metaA.group ?: metaA.id
    def labelB = metaB.group ?: metaB.id
    def prefix = task.ext.prefix ?: "jaccard_${toolA}_${metaA.id}_vs_${toolB}_${metaB.id}"
    """
    bedtools sort -i ${peakA} -g ${chrom_sizes} > a.sorted.bed
    bedtools sort -i ${peakB} -g ${chrom_sizes} > b.sorted.bed
    bedtools jaccard -a a.sorted.bed -b b.sorted.bed -g ${chrom_sizes} |\\
        tail -n 1 |\\
        awk -v fA=\$(basename ${peakA}) -v fB=\$(basename ${peakB}) -v lA=${labelA} -v lB=${labelB} -v tA=${toolA} -v tB=${toolB} \\
            'BEGIN{OFS="\\t"}{print fA,lA,tA,fB,lB,tB,\$1,\$2,\$3,\$4}' > \\
        ${prefix}.txt
    """

    stub:
    def prefix = task.ext.prefix ?: "jaccard_${toolA}_${metaA.id}_vs_${toolB}_${metaB.id}"
    """
    touch ${prefix}.txt
    """
}
