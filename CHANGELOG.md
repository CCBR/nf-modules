## nf-modules development version

### New modules

- Add `mosuite/plotcorrheatmap` for clustered sample correlation heatmaps with configurable annotations and image dimensions. (#85, @kelly-sovacool)
- Add `mosuite/*` modules for count processing, differential analysis, plotting, and dataset table export with the MOSuite R package. (#85, @kelly-sovacool)
- Add `fusion/arriba` for paired-end gene-fusion detection. It accepts STAR indexes built with or without a GTF. (#78, @kelly-sovacool)
- Add `arriba/visualisation` to plot fusion calls as PDFs. (#78, @kelly-sovacool)

### New subworkflows

- Add `mosuite` to run differential multi-omics analysis from count and metadata tables without a MOSuite-Nextflow checkout. (#85, @kelly-sovacool)
- Add `arriba` to call fusions, sort and index the chimeric BAM, and render fusion plots using RENEE's container. (#78, @kelly-sovacool)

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
