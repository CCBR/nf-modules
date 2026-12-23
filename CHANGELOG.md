## nf-modules development version

- Add MOSuite modules and a subworkflow for differential analysis of count and metadata tables. (#85, @kelly-sovacool)
  - Add `mosuite/*` modules for count processing, differential analysis, plotting, and dataset table export with the MOSuite R package.
  - Add `mosuite/plotcorrheatmap` for clustered sample correlation heatmaps with configurable annotations and image dimensions.
  - Add the `mosuite` subworkflow to run the analysis without a MOSuite-Nextflow checkout.
- Add RECAP support for recalibrating peak p-values and producing BED5 peaks. (#49, @kelly-sovacool)
  - Add the RECAP/MACS module for recalibrating peak p-values from stranded BED reads.
  - Add the `RECAP` subworkflow to produce recalibrated BED peaks from treatment and control tagAlign reads.
  - Use the RECAP `v0.4.0` container.
  - Add `recap/tobed` to convert RECAP peak tables to BED5.
  - Add `recap/sicer` and `recap/diffreps` to recalibrate SICER2 and diffReps peaks.
  - Add `recap/remix` and `recap/recalibrate` to recalibrate peaks from any peak caller.
  - Let the `RECAP` subworkflow run any combination of MACS2, SICER2, and diffReps, recording each in `meta.peak_caller`.
  - Convert SICER2, diffReps, and generic RECAP tables to BED5 with `recap/tobed`.
- Add Arriba support for paired-end gene-fusion detection and visualization. (#78, @kelly-sovacool)
  - Add `fusion/arriba`, which accepts STAR indexes built with or without a GTF.
  - Add `arriba/visualisation` to plot fusion calls as PDFs.
  - Add the `arriba` subworkflow to call fusions, sort and index the chimeric BAM, and render fusion plots using RENEE's container.

## nf-modules 0.2.0

### New modules

- bedops/bedmap (#37)
- bedtools/map (#37)
- bedtools/merge (#37,#39)
- bedtools/sort (#37)
- cat/cat (#37)
- cat/fastq (#37)
- custom/combinepeakcounts (#37)
- custom/consensuspeaks (#37)
- custom/formatmergedbed (#39,#41)
- custom/normalizepeaks (#37,#39,#41)
- custom/bed2saf (#50)
- sort/bed (#39)

### New subworkflows

- consensus_peaks (#37,#39)

## nf-modules 0.1.0

Our documentation website is now live: <https://ccbr.github.io/nf-modules/> (#16)

### New modules

- bwa/index
- bwa/mem
  - also runs samtools sort & outputs index in bai format. (#12)
- custom/bam2fastq (#14,#22)
- custom/convertsicer (#36)
- custom/countfastq (#32)
- cutadapt (#11)
- khmer/uniquekmers (#7)
- picard/samtofastq (#21)
- samtools/filteraligned (#13,#20)
- samtools/sort (#24,#28)

### New subworkflows

- filter_blacklist (#17,#27)
