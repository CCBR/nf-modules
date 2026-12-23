#!/bin/bash
python3 - <<'PY'
import csv
import math
import sys


def main(input_filename, output_filename):
    with open(input_filename, newline="") as infile:
        rows = csv.DictReader(
            (line for line in infile if line.strip() and not line.startswith("#")),
            delimiter="\\t",
        )
        required = {"chr", "start", "end", "name", "RECAP"}
        missing = required.difference(rows.fieldnames or [])
        if missing:
            raise ValueError(
                f"{input_filename}: missing columns: {', '.join(sorted(missing))}"
            )

        with open(output_filename, "w", newline="") as outfile:
            bed = csv.writer(outfile, delimiter="\\t", lineterminator="\\n")
            for row in rows:
                start = int(row["start"]) - 1
                end = int(row["end"])
                pvalue = float(row["RECAP"])
                if not 0 <= start < end or not 0 <= pvalue <= 1:
                    raise ValueError(
                        f"{input_filename}: invalid interval or RECAP p-value for {row['name']}"
                    )
                score = max(0.0, -math.log10(max(pvalue, sys.float_info.min)))
                bed.writerow([row["chr"], start, end, row["name"], score])


if __name__ == "__main__":
    main("${report}", "${task.ext.prefix ?: report.baseName}.bed")
PY
