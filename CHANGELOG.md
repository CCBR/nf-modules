## nf-modules development version

- Add the RECAP/MACS module for recalibrating peak p-values from stranded BED reads. (#49, @kelly-sovacool)
- Add the `RECAP` subworkflow to produce recalibrated BED peaks from treatment and control tagAlign reads. (#49, @kelly-sovacool)
- Update `RECAP_MACS` to use the RECAP `0.3.3` container. (#49, @kelly-sovacool)
- Add `recap/tobed` as a reusable module for converting RECAP peak tables to BED5. (#49, @kelly-sovacool)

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
