include { SAMTOOLS_SORT } from '../../../modules/CCBR/samtools/sort/main'

workflow RECAP {

    take:
    ch_bam

    main:

    SAMTOOLS_SORT ( ch_bam )

    emit:
    bam      = SAMTOOLS_SORT.out.bam.map { meta, bam, bai -> tuple(meta, bam) }
    bai      = SAMTOOLS_SORT.out.bam.map { meta, bam, bai -> tuple(meta, bai) }
    csi      = SAMTOOLS_SORT.out.csi
    versions = SAMTOOLS_SORT.out.versions.first()
}
