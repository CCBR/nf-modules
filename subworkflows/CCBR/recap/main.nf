include { RECAP_MACS } from '../../../modules/CCBR/recap/macs/main'

process RECAP_TO_BED {
    tag { meta.id }
    label 'process_single'
    container 'nciccbr/recap:0.3.0'

    input:
    tuple val(meta), path(report)

    output:
    tuple val(meta), path("${report.baseName}.bed"), emit: peaks

    script:
    template 'recap_to_bed.py'

    stub:
    """
    touch "${report.baseName}.bed"
    """
}

workflow RECAP {

    take:
    ch_tagalign

    main:
    RECAP_MACS ( ch_tagalign )
    RECAP_TO_BED ( RECAP_MACS.out.recap )

    emit:
    recap    = RECAP_MACS.out.recap
    peaks    = RECAP_TO_BED.out.peaks
    versions = RECAP_MACS.out.versions_macs2
}
