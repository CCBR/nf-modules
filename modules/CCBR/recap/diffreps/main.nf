process RECAP_DIFFREPS {
    tag { meta.id }
    label 'process_single'
    container 'nciccbr/recap:v0.4.0'

    input:
    tuple val(meta), path(chip, stageAs: 'treatment.bed'), path(control, stageAs: 'control.bed')
    path(chrom_sizes)

    output:
    tuple val(meta), path("${task.ext.prefix ?: meta.id}/diffReps_RECAP/*.txt"), emit: recap
    tuple val("${task.process}"), val('diffreps'), eval('grep -m1 "^our .VERSION" "$(command -v diffReps.pl)" | tr -dc 0-9.'), topic: versions, emit: versions_diffreps
    tuple val("${task.process}"), val('recap'), eval('grep -m1 "^our .version" "$(command -v RECAP.pl)" | tr -dc 0-9.'), topic: versions, emit: versions_recap

    when:
    task.ext.when == null || task.ext.when

    script:
    def args = task.ext.args ?: '-b 1 -e 33 -s 20241211'
    def prefix = task.ext.prefix ?: meta.id
    """
    mkdir -p "${prefix}"
    RECAP_diffReps.sh \\
        -i "\$PWD" \\
        -t "${chip}" \\
        -c "${control}" \\
        -o "\$PWD/${prefix}" \\
        -l "\$PWD/${chrom_sizes}" \\
        ${args}
    """

    stub:
    def prefix = task.ext.prefix ?: meta.id
    """
    mkdir -p "${prefix}/diffReps_RECAP"
    touch "${prefix}/diffReps_RECAP/${chip.baseName}.RECAP.bootstrap_1.txt"
    """
}
