process SICER2_SICER {
    tag { meta.id }
    label 'process_high'
    container 'nciccbr/ccbr_sicer2_1.0.3:v1'

    input:
    tuple val(meta), path(chip), path(control), val(fraglen)
    val(genome_frac)
    val(species)

    output:
    tuple val(meta), path("*-islands-summary"), emit: peak
    tuple val(meta), path("*-island.bed")     , emit: island_bed
    tuple val(meta), path("*.scoreisland")    , emit: scoreisland
    tuple val(meta), path("*-normalized.wig") , emit: wig
    tuple val("${task.process}"), val('sicer2'), eval('python3 -c "from importlib.metadata import version; print(version(\'SICER2\'))"'), topic: versions, emit: versions_sicer2

    when:
    task.ext.when == null || task.ext.when

    script:
    def args = task.ext.args ?: '-rt 100 -w 300 -g 600 -fdr 1E-2'
    """
    sicer \\
        -t ${chip} \\
        -c ${control} \\
        -s ${species} \\
        -f ${fraglen} \\
        -egf ${genome_frac} \\
        -cpu ${task.cpus} \\
        ${args}
    """

    stub:
    """
    for ext in -W300-G600-islands-summary -W300-G600-FDR0.01-island.bed -W300.scoreisland -W300-normalized.wig; do
        touch ${chip.baseName}\${ext}
    done
    """
}
