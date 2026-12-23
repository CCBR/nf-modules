process RECAP_REMIX {
    tag { meta.id }
    label 'process_single'
    container 'nciccbr/recap:v0.4.0'

    input:
    tuple val(meta), path(chip, stageAs: 'treatment.bed'), path(control, stageAs: 'control.bed')

    output:
    tuple val(meta), path('re-mix/treatment.bootstrap_*.bed'), path('re-mix/control.bootstrap_*.bed'), emit: remix
    tuple val("${task.process}"), val('recap_remix'), eval('grep -m1 "^VERSION=" "$(command -v RECAP_Re-Mix.sh)" | tr -dc 0-9.'), topic: versions, emit: versions_recap

    when:
    task.ext.when == null || task.ext.when

    script:
    def args = task.ext.args ?: '-m unequal -b 1 -s 20241211'
    """
    RECAP_Re-Mix.sh \\
        -i "\$PWD" \\
        -t treatment.bed \\
        -c control.bed \\
        -o "\$PWD" \\
        ${args}
    """

    stub:
    """
    mkdir -p re-mix
    touch "re-mix/treatment.bootstrap_1.bed" "re-mix/control.bootstrap_1.bed"
    """
}
