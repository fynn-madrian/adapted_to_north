library(tidyverse)

focal    <- "PWC"
sister   <- "FBC"
outgroup <- "Farmer_Iran"
trio_name <- paste(focal, sister, outgroup, sep = "_")

pbs_dir <- "statistical_analysis/output/pbs"

win   <- read_tsv(file.path(pbs_dir, paste0("pbs_windows_", trio_name, ".tsv")), show_col_types = FALSE)
sites <- read_tsv(file.path(pbs_dir, paste0("pbs_sites_",   trio_name, ".tsv")), show_col_types = FALSE)


pbs_ceiling <- -log(1 - 0.999)
sum(sites$pbs >= pbs_ceiling - 1e-6)

summary(win$end - win$start)

cutoff <- quantile(win$pbs, 0.999)   # top 0.1% of windows

regions <- win %>%
  filter(pbs >= cutoff) %>%
  arrange(chr, window) %>%
  group_by(chr) %>%
  mutate(region = cumsum(is.na(lag(window)) | window - lag(window) > 1)) %>%
  group_by(chr, region) %>%
  summarise(start     = min(start),
            end       = max(end),
            n_windows = n(),
            max_pbs   = max(pbs),
            .groups   = "drop") %>%
  arrange(-max_pbs)

regions
write_tsv(regions, file.path(pbs_dir, paste0("pbs_regions_", trio_name, ".tsv")))

chr_offsets <- win %>%
  group_by(chr) %>%
  summarise(len = max(end), .groups = "drop") %>%
  arrange(chr) %>%
  mutate(offset = lag(cumsum(as.numeric(len)), default = 0),
         mid    = offset + len / 2)

win_plot <- win %>%
  left_join(chr_offsets, by = "chr") %>%
  mutate(x       = offset + (start + end) / 2,
         shade   = factor(chr %% 2),
         outlier = pbs >= cutoff)

p_manhattan <- ggplot(win_plot, aes(x, pbs)) +
  geom_point(aes(colour = shade), size = 0.4, data = filter(win_plot, !outlier)) +
  geom_point(colour = "firebrick", size = 0.9, data = filter(win_plot, outlier)) +
  geom_hline(yintercept = cutoff, linetype = "dashed", linewidth = 0.3) +
  scale_colour_manual(values = c("grey35", "grey65"), guide = "none") +
  scale_x_continuous(breaks = chr_offsets$mid, labels = chr_offsets$chr,
                     expand = c(0.01, 0)) +
  labs(x = "Chromosome",
       y = paste0("PBS, ", focal, " branch"),
       title = paste0("PBS: ", focal, " vs ", sister, ", outgroup ", outgroup),
       subtitle = "Dashed line: 99.9th percentile") +
  theme_classic(base_size = 11)

ggsave(file.path(pbs_dir, paste0("pbs_manhattan_", trio_name, ".png")), p_manhattan,
       width = 10, height = 3.5, dpi = 300)


p_hist <- ggplot(win, aes(pbs)) +
  geom_histogram(bins = 200) +
  geom_vline(xintercept = cutoff, linetype = "dashed") +
  scale_y_log10() +
  labs(x = "Windowed PBS", y = "Windows (log scale)") +
  theme_classic(base_size = 11)

ggsave(file.path(pbs_dir, paste0("pbs_hist_", trio_name, ".png")), p_hist,
       width = 5, height = 3.5, dpi = 300)


top   <- regions[1, ]
flank <- 500e3

zoom_sites <- sites %>%
  filter(chr == top$chr, pos >= top$start - flank, pos <= top$end + flank) %>%
  select(pos, fst_fs, fst_fo, fst_so) %>%
  pivot_longer(-pos, names_to = "pair", values_to = "fst") %>%
  mutate(pair = recode(pair,
                       fst_fs = paste(focal, sister, sep = " - "),
                       fst_fo = paste(focal, outgroup, sep = " - "),
                       fst_so = paste(sister, outgroup, sep = " - ")))

p_zoom <- ggplot(zoom_sites, aes(pos / 1e6, fst)) +
  annotate("rect", xmin = top$start / 1e6, xmax = top$end / 1e6,
           ymin = -Inf, ymax = Inf, fill = "firebrick", alpha = 0.1) +
  geom_point(size = 0.6) +
  facet_wrap(~pair, ncol = 1) +
  labs(x = paste0("chr", top$chr, " position (Mb)"), y = "Per-site FST") +
  theme_classic(base_size = 11)

ggsave(file.path(pbs_dir, paste0("pbs_zoom_top_", trio_name, ".png")), p_zoom,
       width = 7, height = 6, dpi = 300)
