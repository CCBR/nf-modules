process CUSTOM_CALCGENOMEFRAC {
    tag { meta.id }
    label 'process_single'
    container 'python:3.14.7'

    input:
    tuple val(meta), path(chrom_sizes)
    val(effective_genome_size)

    output:
    tuple val(meta), eval('cat genome_frac.txt'), emit: genome_frac
    tuple val("${task.process}"), val('python'), eval('python --version 2>&1 | sed "s/^Python //"'), topic: versions, emit: versions_python

    when:
    task.ext.when == null || task.ext.when

    script:
    template 'calc_effective_genome_fraction.sh'

    stub:
    """
    echo 0.75 > genome_frac.txt
    """
}
