#!/usr/bin/env bash

cat > plot_peak_widths.R <<'RSCRIPT'
# Combine peak coordinates from all samples and peak callers and plot peak widths.
# Adapted from CCBR/CHAMPAGNE bin/plot_peak_widths.R and the GET_PEAK_META and CONCAT_PEAK_META processes.
library(dplyr)
library(ggplot2)
library(readr)
library(scales)

set.seed(20230926)

sample_ids <- c(${r_sample_ids})
peak_tools <- c(${r_peak_tools})
peak_files <- c(${r_peak_files})

read_peaks <- function(peak_file, sample_id, tool) {
  if (file.size(peak_file) == 0) {
    return(NULL)
  }
  dat <- read_tsv(
    peak_file,
    col_names = FALSE,
    col_types = cols(.default = col_character()),
    comment = "#"
  )
  tibble(
    sample_id = sample_id,
    tool = tool,
    chrom = dat[[1]],
    chromStart = as.numeric(dat[[2]]),
    chromEnd = as.numeric(dat[[3]])
  )
}

peak_dat <- mapply(read_peaks, peak_files, sample_ids, peak_tools, SIMPLIFY = FALSE) %>%
  bind_rows() %>%
  bind_rows(tibble(
    sample_id = character(),
    tool = character(),
    chrom = character(),
    chromStart = numeric(),
    chromEnd = numeric()
  )) %>%
  arrange(sample_id, tool, chrom, chromStart, chromEnd)
write_tsv(peak_dat, "peak_meta.tsv")

peak_dat <- peak_dat %>%
  mutate(peak_width = chromEnd - chromStart)
if (nrow(peak_dat) == 0) {
  ggsave(
    filename = "peak_widths_histogram.png",
    plot = ggplot() +
      annotate("text", x = 0, y = 0, label = "No peaks called") +
      theme_void(),
    device = "png",
    dpi = 300,
    height = 4,
    width = 6
  )
  quit(save = "no")
}
tools <- peak_dat %>%
  pull(tool) %>%
  unique()
if (length(tools) > 1) {
  peak_dat <- peak_dat %>%
    filter(tool != "gem") # exclude gem because width is always 200
}

plot_sample_ids <- peak_dat %>%
  pull(sample_id) %>%
  unique()
fill_colors <- viridisLite::viridis(
  n = length(plot_sample_ids),
  alpha = 0.7,
  begin = 0,
  end = 1,
  direction = 1,
  option = "D"
)
names(fill_colors) <- plot_sample_ids

hist_plot <- peak_dat %>%
  ggplot(aes(peak_width, fill = sample_id)) +
  geom_histogram(alpha = 0.7, position = "stack") +
  scale_fill_manual(
    values = fill_colors,
    breaks = names(fill_colors)
  ) +
  guides(
    fill = guide_legend(
      label.position = "bottom",
      title.position = "top"
    )
  ) +
  facet_wrap(~tool, ncol = 1) +
  scale_x_log10(
    breaks = scales::trans_breaks("log10", function(x) 10^x),
    labels = scales::trans_format("log10", scales::math_format(10^.x))
  ) +
  theme_bw() +
  theme(legend.position = "right")

ggsave(
  filename = "peak_widths_histogram.png",
  plot = hist_plot,
  device = "png",
  dpi = 300,
  height = 4,
  width = 6
)
RSCRIPT

Rscript plot_peak_widths.R
