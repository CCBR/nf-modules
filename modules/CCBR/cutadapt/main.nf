process CUTADAPT {
    tag { meta.id }
    label 'process_high'

    container 'nciccbr/ncigb_cutadapt_v1.18@sha256:7b0ccf8f1f175ae68c95ddd629918dc27f9f2e06b232e0c960fc45382065688a'

    input:
        tuple val(meta), path(reads)

    output:
        tuple val(meta), path('*.trim.fastq.gz'), emit: reads
        tuple val(meta), path('*.log')          , emit: log
        path "versions.yml"                    , emit: versions
        tuple val("${task.process}"), val("cutadapt"), eval('cutadapt --version'), topic: versions, emit: versions_cutadapt

    when:
        task.ext.when == null || task.ext.when

    script:
    def prefix = task.ext.prefix ?: "${meta.id}"
    def trimmed  = meta.single_end ? "-o ${prefix}.trim.fastq.gz" : "-o ${prefix}_1.trim.fastq.gz -p ${prefix}_2.trim.fastq.gz"
    def min_length_args = task.ext.args2 ?: (meta.single_end ? '-m 20' : '-m 20:20')
    def default_args = [
            '--nextseq-trim=2',
            '--trim-n -n 5 -O 5',
            '-q 10,10',
            '-b file:/opt2/TruSeq_and_nextera_adapters.consolidated.fa'
        ]
    if (!meta.single_end) {
        default_args += '-B file:/opt2/TruSeq_and_nextera_adapters.consolidated.fa'
    }
    default_args += min_length_args
    def args = task.ext.args == null ? default_args.join(' ') : task.ext.args
    """
    cutadapt \\
        --cores ${task.cpus} \\
        ${args} \\
        ${trimmed} \\
        ${reads} \\
        > ${prefix}.cutadapt.log 2>&1
    cat <<-END_VERSIONS > versions.yml
    "${task.process}":
        cutadapt: \$(cutadapt --version)
    END_VERSIONS
    """

    stub:
    def prefix  = task.ext.prefix ?: "${meta.id}"
    def trimmed = meta.single_end ? "${prefix}.trim.fastq.gz" : "${prefix}_1.trim.fastq.gz ${prefix}_2.trim.fastq.gz"
    """
    touch ${prefix}.cutadapt.log
    for read in ${trimmed}; do
        gzip -n -c </dev/null > "\$read"
    done

    cat <<-END_VERSIONS > versions.yml
    "${task.process}":
        cutadapt: \$(cutadapt --version)
    END_VERSIONS
    """
}
