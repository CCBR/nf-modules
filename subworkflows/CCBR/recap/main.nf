include { RECAP_MACS                  } from '../../../modules/CCBR/recap/macs/main'
include { RECAP_SICER                 } from '../../../modules/CCBR/recap/sicer/main'
include { RECAP_DIFFREPS              } from '../../../modules/CCBR/recap/diffreps/main'
include { RECAP_TOBED as RECAP_TO_BED } from '../../../modules/CCBR/recap/tobed/main'

workflow RECAP {

    take:
    ch_tagalign   // channel: [ val(meta), path(chip), path(control) ]
    peak_callers  // list or comma-separated string of peak callers: macs, sicer, diffreps
    sicer_species // string: SICER2 species, such as hg38 (required for sicer)
    chrom_sizes   // path: chromosome sizes file (required for diffreps)

    main:
    def supported = ['macs', 'sicer', 'diffreps']
    def callers = (peak_callers instanceof CharSequence ? peak_callers.tokenize(',') : peak_callers)
        .collect { it.toString().trim().toLowerCase() }
        .findAll { it }
        .unique()
    if (!callers) {
        error "RECAP: select at least one peak caller from: ${supported.join(', ')}"
    }
    def unsupported = callers - supported
    if (unsupported) {
        error "RECAP: unsupported peak caller(s): ${unsupported.join(', ')}. Choose from: ${supported.join(', ')}"
    }
    if ('sicer' in callers && !sicer_species) {
        error "RECAP: sicer_species is required when running sicer"
    }
    if ('diffreps' in callers && !chrom_sizes) {
        error "RECAP: chrom_sizes is required when running diffreps"
    }

    def add_caller = { caller -> { meta, report -> [meta + [peak_caller: caller], report] } }
    ch_recap = channel.empty()
    ch_versions = channel.empty()

    if ('macs' in callers) {
        RECAP_MACS ( ch_tagalign )
        ch_recap = ch_recap.mix(RECAP_MACS.out.recap.map(add_caller('macs')))
        ch_versions = ch_versions.mix(RECAP_MACS.out.versions_macs2, RECAP_MACS.out.versions_recap)
    }
    if ('sicer' in callers) {
        RECAP_SICER ( ch_tagalign, sicer_species )
        ch_recap = ch_recap.mix(RECAP_SICER.out.recap.map(add_caller('sicer')))
        ch_versions = ch_versions.mix(RECAP_SICER.out.versions_sicer2, RECAP_SICER.out.versions_recap)
    }
    if ('diffreps' in callers) {
        RECAP_DIFFREPS ( ch_tagalign, chrom_sizes )
        ch_recap = ch_recap.mix(RECAP_DIFFREPS.out.recap.map(add_caller('diffreps')))
        ch_versions = ch_versions.mix(RECAP_DIFFREPS.out.versions_diffreps, RECAP_DIFFREPS.out.versions_recap)
    }

    RECAP_TO_BED ( ch_recap )
    ch_versions = ch_versions.mix(RECAP_TO_BED.out.versions_python)

    emit:
    recap    = ch_recap               // channel: [ val(meta + peak_caller), path(report) ]
    peaks    = RECAP_TO_BED.out.peaks // channel: [ val(meta + peak_caller), path(bed) ]
    versions = ch_versions
}
