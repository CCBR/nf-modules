process GEM_GEM {
    tag "${meta.id}"
    label 'process_high'
    container 'nciccbr/ccbr_gem_3.4:v1'

    input:
    tuple val(meta), path(chip), path(control), val(format)
    path(read_dists)
    path(chrom_sizes)
    path(chrom_dir)
    val(effective_genome_size)

    output:
    tuple val(meta), path("${prefix}.GEM_events.filtered.narrowPeak"), emit: peak
    tuple val(meta), path("${prefix}/*GEM_events.narrowPeak")        , emit: unfiltered_peak
    tuple val(meta), path("${prefix}/*GEM_events.txt")               , emit: event
    tuple val("${task.process}"), val('gem'), eval('java -jar $GEMJAR --version 2>&1 | grep -o "version [0-9.]*" | sed "s/version //"'), topic: versions, emit: versions_gem

    when:
    task.ext.when == null || task.ext.when

    script:
    def args = task.ext.args ?: '--fold 3 --k_min 6 --k_max 13 --nrf --outMEME'
    prefix = task.ext.prefix ?: "${meta.id}"
    def control_arg = control ? "--ctrl ${control}" : ''
    // GEM reads paired-end BAM files with its SAM reader
    def gem_format = format == 'BAMPE' ? 'SAM' : format
    // $GEMJAR and the default read distribution are provided by the container
    def read_dist = read_dists ?: '\$(dirname \$GEMJAR)/Read_Distribution_default.txt'
    def memory = task.memory ? "-Xmx${task.memory.toGiga()}G" : ''
    """
    java ${memory} -jar \$GEMJAR \\
        --t ${task.cpus} \\
        --d ${read_dist} \\
        --g ${chrom_sizes} \\
        --genome ${chrom_dir} \\
        --s ${effective_genome_size} \\
        --expt ${chip} \\
        ${control_arg} \\
        --f ${gem_format} \\
        --out ${prefix} \\
        --outNP \\
        ${args}

    # remove peaks that extend past either end of a chromosome
    awk 'BEGIN{OFS="\\t"} NR==FNR{ends[\$1]=\$2; next} \$2 > 0 && \$3 < ends[\$1]' \\
        ${chrom_sizes} ${prefix}/${prefix}.GEM_events.narrowPeak \\
        > ${prefix}.GEM_events.filtered.narrowPeak
    """

    stub:
    prefix = task.ext.prefix ?: "${meta.id}"
    """
    mkdir ${prefix}
    touch ${prefix}/${prefix}.GEM_events.narrowPeak ${prefix}/${prefix}.GEM_events.txt
    touch ${prefix}.GEM_events.filtered.narrowPeak
    """
}
