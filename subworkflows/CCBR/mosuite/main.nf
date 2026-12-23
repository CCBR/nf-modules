include { MOSUITE_CREATEDATASET } from '../../../modules/CCBR/mosuite/createdataset/main'
include { MOSUITE_CLEANRAWCOUNTS } from '../../../modules/CCBR/mosuite/cleanrawcounts/main'
include { MOSUITE_FILTERCOUNTS } from '../../../modules/CCBR/mosuite/filtercounts/main'
include { MOSUITE_NORMALIZECOUNTS } from '../../../modules/CCBR/mosuite/normalizecounts/main'
include { MOSUITE_BATCHCORRECTCOUNTS } from '../../../modules/CCBR/mosuite/batchcorrectcounts/main'
include { MOSUITE_DIFFCOUNTS } from '../../../modules/CCBR/mosuite/diffcounts/main'
include { MOSUITE_FILTERDIFF } from '../../../modules/CCBR/mosuite/filterdiff/main'
include { MOSUITE_PLOTEXPRHEATMAP } from '../../../modules/CCBR/mosuite/plotexprheatmap/main'
include { MOSUITE_PLOTCORRHEATMAP } from '../../../modules/CCBR/mosuite/plotcorrheatmap/main'
include { MOSUITE_PLOTPCA2D } from '../../../modules/CCBR/mosuite/plotpca2d/main'
include { MOSUITE_PLOTPCA3D } from '../../../modules/CCBR/mosuite/plotpca3d/main'
include { MOSUITE_PLOTVOLCANOENHANCED } from '../../../modules/CCBR/mosuite/plotvolcanoenhanced/main'
include { MOSUITE_PLOTVOLCANOSUMMARY } from '../../../modules/CCBR/mosuite/plotvolcanosummary/main'
include { MOSUITE_PLOTVENNDIAGRAM } from '../../../modules/CCBR/mosuite/plotvenndiagram/main'
include { MOSUITE_EXPORTPROPERTIES } from '../../../modules/CCBR/mosuite/exportproperties/main'

workflow MOSUITE {
    take:
    ch_input // channel: [ meta, samplesheet, counts ]
    design  // map: group_colname, batch_colname, contrasts; optional label_colname
    options // map: module name to its named arguments

    main:
    for (field in ['group_colname', 'batch_colname', 'contrasts']) {
        if (!(design[field] instanceof CharSequence) || !design[field].trim()) {
            error "MOSUITE requires a nonempty design.${field}"
        }
    }

    def defaults = [
        createdataset: [:],
        cleanrawcounts: [:],
        filtercounts: [group_colname: design.group_colname, label_colname: design.label_colname],
        normalizecounts: [group_colname: design.group_colname, label_colname: design.label_colname],
        batchcorrectcounts: [
            batch_colname: design.batch_colname,
            covariates_colnames: design.group_colname,
            label_colname: design.label_colname,
        ],
        diffcounts: [
            covariates_colnames: "${design.group_colname},${design.batch_colname}",
            contrast_colname: design.group_colname,
            contrasts: design.contrasts,
        ],
        filterdiff: [:],
        plotexprheatmap: [
            group_colname: design.group_colname,
            label_colname: design.label_colname,
            group_columns: "${design.group_colname},${design.batch_colname}",
        ],
        plotpca2d: [group_colname: design.group_colname, label_colname: design.label_colname],
        plotcorrheatmap: [group_colname: design.group_colname, label_colname: design.label_colname],
        plotpca3d: [group_colname: design.group_colname, label_colname: design.label_colname],
        plotvolcanoenhanced: [:],
        plotvolcanosummary: [:],
        plotvenndiagram: [:],
    ]
    def unknownModules = options.keySet() - defaults.keySet()
    if (unknownModules) {
        error "Unknown MOSUITE option modules: ${unknownModules.join(', ')}"
    }

    MOSUITE_CREATEDATASET(ch_input, defaults.createdataset + (options.createdataset ?: [:]))
    MOSUITE_CLEANRAWCOUNTS(MOSUITE_CREATEDATASET.out.moo, defaults.cleanrawcounts + (options.cleanrawcounts ?: [:]))
    MOSUITE_FILTERCOUNTS(MOSUITE_CLEANRAWCOUNTS.out.moo, defaults.filtercounts + (options.filtercounts ?: [:]))
    MOSUITE_NORMALIZECOUNTS(MOSUITE_FILTERCOUNTS.out.moo, defaults.normalizecounts + (options.normalizecounts ?: [:]))
    MOSUITE_BATCHCORRECTCOUNTS(MOSUITE_NORMALIZECOUNTS.out.moo, defaults.batchcorrectcounts + (options.batchcorrectcounts ?: [:]))
    MOSUITE_DIFFCOUNTS(MOSUITE_FILTERCOUNTS.out.moo, defaults.diffcounts + (options.diffcounts ?: [:]))
    MOSUITE_FILTERDIFF(MOSUITE_DIFFCOUNTS.out.moo, defaults.filterdiff + (options.filterdiff ?: [:]))
    MOSUITE_PLOTEXPRHEATMAP(MOSUITE_NORMALIZECOUNTS.out.moo, defaults.plotexprheatmap + (options.plotexprheatmap ?: [:]))
    MOSUITE_PLOTCORRHEATMAP(MOSUITE_NORMALIZECOUNTS.out.moo, defaults.plotcorrheatmap + (options.plotcorrheatmap ?: [:]))
    MOSUITE_PLOTPCA2D(MOSUITE_NORMALIZECOUNTS.out.moo, defaults.plotpca2d + (options.plotpca2d ?: [:]))
    MOSUITE_PLOTPCA3D(MOSUITE_NORMALIZECOUNTS.out.moo, defaults.plotpca3d + (options.plotpca3d ?: [:]))
    MOSUITE_PLOTVOLCANOENHANCED(MOSUITE_FILTERDIFF.out.moo, defaults.plotvolcanoenhanced + (options.plotvolcanoenhanced ?: [:]))
    MOSUITE_PLOTVOLCANOSUMMARY(MOSUITE_FILTERDIFF.out.moo, defaults.plotvolcanosummary + (options.plotvolcanosummary ?: [:]))
    MOSUITE_PLOTVENNDIAGRAM(MOSUITE_FILTERDIFF.out.moo, defaults.plotvenndiagram + (options.plotvenndiagram ?: [:]))
    MOSUITE_EXPORTPROPERTIES(MOSUITE_FILTERDIFF.out.moo)

    ch_versions = MOSUITE_CREATEDATASET.out.versions_mosuite.mix(
        MOSUITE_CLEANRAWCOUNTS.out.versions_mosuite,
        MOSUITE_FILTERCOUNTS.out.versions_mosuite,
        MOSUITE_NORMALIZECOUNTS.out.versions_mosuite,
        MOSUITE_BATCHCORRECTCOUNTS.out.versions_mosuite,
        MOSUITE_DIFFCOUNTS.out.versions_mosuite,
        MOSUITE_FILTERDIFF.out.versions_mosuite,
        MOSUITE_PLOTEXPRHEATMAP.out.versions_mosuite,
        MOSUITE_PLOTCORRHEATMAP.out.versions_mosuite,
        MOSUITE_PLOTPCA2D.out.versions_mosuite,
        MOSUITE_PLOTPCA3D.out.versions_mosuite,
        MOSUITE_PLOTVOLCANOENHANCED.out.versions_mosuite,
        MOSUITE_PLOTVOLCANOSUMMARY.out.versions_mosuite,
        MOSUITE_PLOTVENNDIAGRAM.out.versions_mosuite,
        MOSUITE_EXPORTPROPERTIES.out.versions_mosuite
    )

    emit:
    create_moo = MOSUITE_CREATEDATASET.out.moo // channel: [ meta, path ]
    clean_moo = MOSUITE_CLEANRAWCOUNTS.out.moo // channel: [ meta, path ]
    clean_figures = MOSUITE_CLEANRAWCOUNTS.out.figures // channel: [ meta, path ]
    filter_moo = MOSUITE_FILTERCOUNTS.out.moo // channel: [ meta, path ]
    filter_figures = MOSUITE_FILTERCOUNTS.out.figures // channel: [ meta, path ]
    filter_tables = MOSUITE_FILTERCOUNTS.out.tables // channel: [ meta, path, path ]
    normalize_moo = MOSUITE_NORMALIZECOUNTS.out.moo // channel: [ meta, path ]
    normalize_figures = MOSUITE_NORMALIZECOUNTS.out.figures // channel: [ meta, path ]
    batch_moo = MOSUITE_BATCHCORRECTCOUNTS.out.moo // channel: [ meta, path ]
    batch_figures = MOSUITE_BATCHCORRECTCOUNTS.out.figures // channel: [ meta, path ]
    diff_moo = MOSUITE_DIFFCOUNTS.out.moo // channel: [ meta, path ]
    diff_figures = MOSUITE_DIFFCOUNTS.out.figures // channel: [ meta, path ]
    diff_table = MOSUITE_DIFFCOUNTS.out.table // channel: [ meta, path ]
    filter_diff_moo = MOSUITE_FILTERDIFF.out.moo // channel: [ meta, path ]
    filter_diff_figures = MOSUITE_FILTERDIFF.out.figures // channel: [ meta, path ]
    heatmap_moo = MOSUITE_PLOTEXPRHEATMAP.out.moo // channel: [ meta, path ]
    heatmap_figures = MOSUITE_PLOTEXPRHEATMAP.out.figures // channel: [ meta, path ]
    corr_heatmap_figures = MOSUITE_PLOTCORRHEATMAP.out.figures // channel: [ meta, path ]
    pca_2d_figures = MOSUITE_PLOTPCA2D.out.figures // channel: [ meta, path ]
    pca_2d_html = MOSUITE_PLOTPCA2D.out.html // channel: [ meta, path ]
    pca_3d_figures = MOSUITE_PLOTPCA3D.out.figures // channel: [ meta, path ]
    volcano_enhanced_data = MOSUITE_PLOTVOLCANOENHANCED.out.data // channel: [ meta, path ]
    volcano_enhanced_figures = MOSUITE_PLOTVOLCANOENHANCED.out.figures // channel: [ meta, path ]
    volcano_summary_data = MOSUITE_PLOTVOLCANOSUMMARY.out.data // channel: [ meta, path ]
    volcano_summary_figures = MOSUITE_PLOTVOLCANOSUMMARY.out.figures // channel: [ meta, path ]
    venn_data = MOSUITE_PLOTVENNDIAGRAM.out.data // channel: [ meta, path ]
    venn_figures = MOSUITE_PLOTVENNDIAGRAM.out.figures // channel: [ meta, path ]
    moo_properties = MOSUITE_EXPORTPROPERTIES.out.properties // channel: [ meta, path ]
    versions = ch_versions // channel: [ process, tool, version ]
}
