include { RECAP_MACS } from '../../../modules/CCBR/recap/macs/main'
include { RECAP_TOBED as RECAP_TO_BED } from '../../../modules/CCBR/recap/tobed/main'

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
