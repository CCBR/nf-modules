#!/bin/bash
python3 - <<'PY'
import csv
import math
import sys

CHROM_COLUMNS = ("chr", "chrom", "Chrom", "chromosome", "seqnames")
START_COLUMNS = ("start", "Start", "chromStart")
END_COLUMNS = ("end", "End", "chromEnd")
# SICER2 summaries have no header row, so RECAP.pl --header 0 output has none either.
SICER_COLUMNS = (
    "chrom", "start", "end", "ChIP_island_read_count", "CONTROL_island_read_count",
    "p_value", "fold_change", "FDR", "RECAP", "BH(RECAP)",
)


def pick(columns, candidates, input_filename):
    for column in candidates:
        if column in columns:
            return column
    raise ValueError(
        f"{input_filename}: missing column; expected one of: {', '.join(candidates)}"
    )


def detect_format(columns):
    # start_offset and end_offset convert each caller's coordinates to 0-based half-open BED.
    if "abs_summit" in columns:
        return "macs", -1, 0
    if "ChIP_island_read_count" in columns:
        return "sicer", 0, 1
    if "Treatment.cnt" in columns:
        return "diffreps", -1, 0
    return "bed", 0, 0


def main(input_filename, output_filename):
    with open(input_filename, newline="") as infile:
        lines = [line for line in infile if line.strip() and not line.startswith("#")]
        first = lines[0].split("\\t") if lines else []
        headerless = not lines or (len(first) > 1 and first[1].strip().isdigit())
        rows = csv.DictReader(
            lines, fieldnames=SICER_COLUMNS if headerless else None, delimiter="\\t"
        )
        columns = rows.fieldnames or []
        if "RECAP" not in columns:
            raise ValueError(f"{input_filename}: missing column: RECAP")
        _, start_offset, end_offset = detect_format(columns)
        chrom_col = pick(columns, CHROM_COLUMNS, input_filename)
        start_col = pick(columns, START_COLUMNS, input_filename)
        end_col = pick(columns, END_COLUMNS, input_filename)
        name_col = "name" if "name" in columns else None

        with open(output_filename, "w", newline="") as outfile:
            bed = csv.writer(outfile, delimiter="\\t", lineterminator="\\n")
            for row in rows:
                chrom = row[chrom_col]
                start = int(row[start_col]) + start_offset
                end = int(row[end_col]) + end_offset
                name = row[name_col] if name_col else f"{chrom}:{start}-{end}"
                pvalue = float(row["RECAP"])
                if not 0 <= start < end or not 0 <= pvalue <= 1:
                    raise ValueError(
                        f"{input_filename}: invalid interval or RECAP p-value for {name}"
                    )
                score = max(0.0, -math.log10(max(pvalue, sys.float_info.min)))
                bed.writerow([chrom, start, end, name, score])


if __name__ == "__main__":
    main("${report}", "${task.ext.prefix ?: report.baseName}.bed")
PY
