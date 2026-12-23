process RECAP_SICER {
    tag { meta.id }
    label 'process_single'
    container 'nciccbr/recap:v0.4.0'

    input:
    tuple val(meta), path(chip, stageAs: 'treatment.bed'), path(control, stageAs: 'control.bed')
    val(species)

    output:
    tuple val(meta), path("${task.ext.prefix ?: meta.id}/SICER_RECAP/*-islands-summary"), emit: recap
    tuple val("${task.process}"), val('sicer2'), eval('python3 -c "from importlib.metadata import version; print(version(\'SICER2\'))"'), topic: versions, emit: versions_sicer2
    tuple val("${task.process}"), val('recap'), eval('grep -m1 "^our .version" "$(command -v RECAP.pl)" | tr -dc 0-9.'), topic: versions, emit: versions_recap

    when:
    task.ext.when == null || task.ext.when

    script:
    def args = task.ext.args ?: '-b 1 -e 0 -w 200 -g 600 -s 20241211'
    def prefix = task.ext.prefix ?: meta.id
    """
    mkdir -p "${prefix}"
    RECAP_SICER.sh \\
        -i "\$PWD" \\
        -t "${chip}" \\
        -c "${control}" \\
        -o "\$PWD/${prefix}" \\
        --genome "${species}" \\
        ${args}
    """

    stub:
    def prefix = task.ext.prefix ?: meta.id
    """
    mkdir -p "${prefix}/SICER_RECAP"
    touch "${prefix}/SICER_RECAP/${chip.baseName}.RECAP.bootstrap_1-W200-G600-islands-summary"
    """
}
