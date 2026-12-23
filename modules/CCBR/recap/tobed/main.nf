process RECAP_TOBED {
    tag { meta.id }
    label 'process_single'
    container 'nciccbr/recap:v0.4.0'

    input:
    tuple val(meta), path(report)

    output:
    tuple val(meta), path("${task.ext.prefix ?: report.baseName}.bed"), emit: peaks
    tuple val("${task.process}"), val('python'), eval('python3 --version | sed "s/^Python //"'), topic: versions, emit: versions_python

    when:
    task.ext.when == null || task.ext.when

    script:
    template 'recap_to_bed.sh'

    stub:
    def prefix = task.ext.prefix ?: report.baseName
    """
    touch "${prefix}.bed"
    """
}
