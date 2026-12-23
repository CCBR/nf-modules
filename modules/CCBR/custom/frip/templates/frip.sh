#!/usr/bin/env bash
export OPENBLAS_NUM_THREADS=1

python3 - <<'PYTHON'
"""
Calculate the fraction of reads in peaks (FRiP) for one BAM file and one peak file.

Adapted from CCBR/CHAMPAGNE bin/frip.py by Tovah Markowitz, which came from
https://github.com/CCBR/Pipeliner/blob/86c6ccaa3d58381a0ffd696bbf9c047e4f991f9e/Results-template/Scripts/frip.py
"""
import pandas as pd
import pysam
from pybedtools import BedTool


def count_reads_in_bed(bam, bedfile, genomefile):
    peaks = BedTool(bedfile).sort(g=genomefile)
    return BedTool(bam).intersect(peaks, bed=True, stream=True).count()


def count_reads_in_bam(bam):
    return pysam.AlignmentFile(bam).mapped


def measure_bedfile_coverage(bedfile, genomefile):
    return BedTool(bedfile).sort(g=genomefile).total_coverage()


def clip_bamfile_name(bamfile):
    filename = bamfile.split("/")[-1]
    sample = filename.split(".")[0]
    condition = ".".join(filename.split(".")[1:-1])
    return sample, condition


def calc_frip(bamfile, bedfile, genomefile, bedtool, bedsample):
    nreads = count_reads_in_bam(bamfile)
    noverlaps = count_reads_in_bed(bamfile, bedfile, genomefile)
    frip = float(noverlaps) / nreads if nreads else 0.0
    nbases = measure_bedfile_coverage(bedfile, genomefile) / 1000000
    bamsample, condition = clip_bamfile_name(bamfile)
    return pd.DataFrame(
        [[bedtool, bedsample, bamsample, condition, nreads, noverlaps, frip, nbases]],
        columns=[
            "bedtool",
            "bedsample",
            "bamsample",
            "bamcondition",
            "n_reads",
            "n_overlap_reads",
            "FRiP",
            "n_basesM",
        ],
    )


if __name__ == "__main__":
    calc_frip("${bam}", "${peaks}", "${chrom_sizes}", "${peak_tool}", "${meta.id}").to_csv(
        "${prefix}.FRiP.txt", sep="\\t", index=False
    )
PYTHON
