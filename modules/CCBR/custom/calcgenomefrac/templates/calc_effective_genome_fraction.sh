#!/usr/bin/env bash

python3 - <<'PYTHON'
"""
Calculate the effective genome fraction: the effective genome size divided by
the total length of the primary chromosomes (contigs without "_" in the name).

Adapted from CCBR/CHAMPAGNE bin/calc_effective_genome_fraction.py, which was
adapted from https://github.com/CCBR/Pipeliner/blob/86c6ccaa3d58381a0ffd696bbf9c047e4f991f9e/Rules/ChIPseq.snakefile#L69-L83
"""


def calc_egf(effective_genome_size, chrom_sizes_lines):
    chrom_lengths = {
        line.split()[0]: int(line.split()[1])
        for line in chrom_sizes_lines
        if line.strip()
    }
    chrom_len_sum = sum(
        length for chrom, length in chrom_lengths.items() if "_" not in chrom
    )
    frac = effective_genome_size / chrom_len_sum
    if not (0 < frac <= 1):
        raise ValueError(f"Effective genome fraction ({frac}) is not between 0 and 1.")
    return frac


def main(chrom_sizes_filename, effective_genome_size, outfilename):
    with open(chrom_sizes_filename, "r") as infile:
        chrom_sizes = infile.readlines()
    with open(outfilename, "w") as outfile:
        outfile.write(f"{calc_egf(effective_genome_size, chrom_sizes)}\\n")


if __name__ == "__main__":
    main("${chrom_sizes}", int(float("${effective_genome_size}")), "genome_frac.txt")
PYTHON
