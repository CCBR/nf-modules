process RECAP_RECALIBRATE {
    tag { meta.id }
    label 'process_single'
    container 'nciccbr/recap:v0.4.0'

    input:
    tuple val(meta), path(original, stageAs: 'original/*'), path(remix, stageAs: 'remix/*')

    output:
    tuple val(meta), path("${task.ext.prefix ?: "${original.baseName}.RECAP"}.${original.extension ?: 'txt'}"), emit: recap
    tuple val("${task.process}"), val('recap'), eval('grep -m1 "^our .version" "$(command -v RECAP.pl)" | tr -dc 0-9.'), topic: versions, emit: versions_recap

    when:
    task.ext.when == null || task.ext.when

    script:
    def args = task.ext.args ?: ''
    def prefix = task.ext.prefix ?: "${original.baseName}.RECAP"
    def header_match = args =~ /--header[ =]+(\d+)/
    if (!header_match.find() || !(args =~ /--pvalCol/) || !(args =~ /--delim/) || !(args =~ /--software/)) {
        error "RECAP_RECALIBRATE requires --header, --pvalCol, --delim, and --software in task.ext.args"
    }
    def header = header_match.group(1)
    """
    # RECAP.pl over-weights earlier bootstraps when given several files, so pool all re-mixed tables into one.
    mkdir -p pooled
    {
        head -n ${header} "${original}"
        for table in remix/*; do
            tail -n +\$(( ${header} + 1 )) "\$table"
        done
    } > pooled/remix.bootstrap_pooled

    RECAP.pl \\
        --dirOrig "\$PWD/original" \\
        --nameOrig "\$(basename "${original}")" \\
        --dirRemix "\$PWD/pooled" \\
        --nameRemix remix \\
        --dirOutput "\$PWD" \\
        --nameOutput "${prefix}.${original.extension ?: 'txt'}" \\
        --bootstrap 1 \\
        ${args}
    """

    stub:
    def prefix = task.ext.prefix ?: "${original.baseName}.RECAP"
    """
    touch "${prefix}.${original.extension ?: 'txt'}"
    """
}
