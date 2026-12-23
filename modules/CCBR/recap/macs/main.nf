process RECAP_MACS {

    label 'process_single'
    container 'nciccbr/recap:v0.4.0'

    input:
        tuple val(meta), path(chip, stageAs: 'treatment.bed'), path(input, stageAs: 'control.bed')

    output:
        tuple val(meta), path("${meta.id}/MACS_RECAP/*.xls"), emit: recap
        tuple val("${task.process}"), val('macs2'), eval('macs2 --version | sed "s/^macs2 //"'), topic: versions, emit: versions_macs2
        tuple val("${task.process}"), val('recap'), eval('grep -m1 "^our .version" "$(command -v RECAP.pl)" | tr -dc 0-9.'), topic: versions, emit: versions_recap

    when:
        task.ext.when == null || task.ext.when

    script:
    def args = task.ext.args ?: '-b 1 -e 31 -s 20241211'
    """
    mkdir -p "${meta.id}"
    RECAP_MACS.sh \\
        -i "\$PWD" \\
        -t "${chip}" \\
        -c "${input}" \\
        -o "\$PWD/${meta.id}" \\
        ${args}
    """

    stub:
    """
    mkdir -p "${meta.id}/MACS_RECAP"
    touch "${meta.id}/MACS_RECAP/${chip.baseName}.RECAP.bootstrap_1_peaks.xls"
    """
}
