#!/usr/bin/env Rscript

parser <- argparse::ArgumentParser(
  description = "Export MOSuite dataset tables",
  allow_abbrev = FALSE
)
parser$add_argument(
  "--moo",
  required = TRUE,
  help = "Input MOSuite dataset RDS"
)
parser$add_argument("--prefix", nargs = "?", default = "moo-properties")
# argparse embeds each argument in a single-quoted Python string.
argv <- encodeString(commandArgs(trailingOnly = TRUE), quote = "'")
r_args <- parser$parse_args(substr(argv, 2L, nchar(argv) - 1L))
r_string <- function(value) {
  if (is.null(value)) "null" else as.character(value)
}

library(MOSuite)

moo <- readr::read_rds(r_args[["moo"]])
write_multiOmicDataSet_properties(moo = moo, output_dir = r_args[["prefix"]])
