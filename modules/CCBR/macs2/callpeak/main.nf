process MACS2_CALLPEAK {
    tag { meta.id }
    label 'process_high'
    container 'nciccbr/ccbr_macs2_2.2.9.1:v1'

    input:
    tuple val(meta), path(chip), path(control), val(format), val(fraglen)
    val(gsize)
    val(peak_type)

    output:
    tuple val(meta), path("*_peaks.{narrowPeak,broadPeak}"), emit: peak
    tuple val(meta), path("*_peaks.xls")                   , emit: xls
    tuple val(meta), path("*_peaks.gappedPeak")            , emit: gapped, optional: true
    tuple val(meta), path("*_summits.bed")                 , emit: summits, optional: true
    tuple val("${task.process}"), val('macs2'), eval('macs2 --version | sed "s/^macs2 //"'), topic: versions, emit: versions_macs2

    when:
    task.ext.when == null || task.ext.when

    script:
    if (!(peak_type in ['narrow', 'broad'])) {
        error "MACS2_CALLPEAK: peak_type must be 'narrow' or 'broad', not '${peak_type}'"
    }
    def is_broad = peak_type == 'broad'
    def args = task.ext.args ?: (is_broad ? '-q 0.01 --keep-dup all --broad-cutoff 0.01' : '-q 0.01 --keep-dup all')
    def prefix = task.ext.prefix ?: "${meta.id}"
    def ctrl = control ? "--control ${control}" : ''
    """
    macs2 callpeak \\
        --treatment ${chip} \\
        ${ctrl} \\
        --gsize ${gsize} \\
        --name ${prefix} \\
        --format ${format} \\
        --nomodel \\
        --extsize ${fraglen} \\
        ${is_broad ? '--broad' : ''} \\
        ${args}
    """

    stub:
    def prefix = task.ext.prefix ?: "${meta.id}"
    def exts = peak_type == 'broad' ? ['peaks.broadPeak', 'peaks.gappedPeak'] : ['peaks.narrowPeak', 'summits.bed']
    """
    for ext in peaks.xls ${exts.join(' ')}; do
        touch ${prefix}_\${ext}
    done
    """
}
