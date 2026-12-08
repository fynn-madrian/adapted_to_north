library(tidyverse)
library(vcfR)

base_dir    <- "/gorilla/proj/northadapt/data/"
output_dir  <- "statistical_analysis/output/fst"
chromosomes <- 1:22
pops_keep   <- NULL

ref_path <- function(chr) {
  file.path(base_dir, "reference/filtered_261207", paste0("chr", chr),
            paste0("ref.downsampled.", chr, ".vcf.gz"))
}

target_path <- function(chr) {
  file.path(base_dir, "target/filtered_261207", paste0("chr", chr),
            paste0("target.phased.", chr, ".vcf.gz"))
}


ref_groups <- read_tsv("inputs/reference/reference_groups.tsv", show_col_types = FALSE) %>%
  select(sample_id = sample, group) %>%
  distinct()

target_groups <- read_tsv("inputs/target/target_cohorts_adjusted.tsv", show_col_types = FALSE) %>%
  select(sample_id = sample, group) %>%
  distinct()

group_stats <- function(vcf, groups) {
  gt <- extract.gt(vcf, element = "GT")

  alt_count <- matrix(str_count(gt, "1"),    nrow(gt), dimnames = dimnames(gt))
  n_alleles <- matrix(str_count(gt, "[01]"), nrow(gt), dimnames = dimnames(gt))

  pops        <- unique(groups$group)
  pop_samples <- lapply(pops, function(g)
    intersect(groups$sample_id[groups$group == g], colnames(gt)))
  names(pop_samples) <- pops

  n   <- sapply(pop_samples, function(s) rowSums(n_alleles[, s, drop = FALSE], na.rm = TRUE))
  alt <- sapply(pop_samples, function(s) rowSums(alt_count[, s, drop = FALSE], na.rm = TRUE))

  site_id <- paste(getCHROM(vcf), getPOS(vcf), getREF(vcf), getALT(vcf), sep = ":")
  rownames(n) <- rownames(alt) <- site_id

  list(freq = alt / n, n = n)
}

pair_parts <- function(p1, p2) {
  p_bar <- (p1 + p2) / 2
  H_T   <- 2 * p_bar * (1 - p_bar)
  H_S   <- (2 * p1 * (1 - p1) + 2 * p2 * (1 - p2)) / 2
  list(num = H_T - H_S, den = H_T)
}

# Column name for a pair, always in sorted order so lookups are predictable
pair_key <- function(a, b) paste(sort(c(a, b)), collapse = "__")

jackknife_se <- function(num, den) {
  k   <- length(num)
  loo <- (sum(num) - num) / (sum(den) - den)
  sqrt((k - 1) / k * sum((loo - mean(loo))^2))
}


freq_tables <- list()
fst_tables  <- list()
chrom_sums  <- list()

for (chr in chromosomes) {
  ref_vcf    <- read.vcfR(ref_path(chr),    verbose = FALSE)
  target_vcf <- read.vcfR(target_path(chr), verbose = FALSE)

  r <- group_stats(ref_vcf, ref_groups)
  t <- group_stats(target_vcf, target_groups)
  rm(ref_vcf, target_vcf)

  common <- intersect(rownames(r$freq), rownames(t$freq))
  freq   <- cbind(r$freq[common, , drop = FALSE], t$freq[common, , drop = FALSE])
  n      <- cbind(r$n[common, , drop = FALSE],    t$n[common, , drop = FALSE])
  rm(r, t)

  if (!is.null(pops_keep)) {
    freq <- freq[, pops_keep, drop = FALSE]
    n    <- n[, pops_keep, drop = FALSE]
  }

  site <- str_split_fixed(common, ":", 4)
  message("chr", chr, ": ", length(common), " shared sites")

  # allele frequencies and allele counts
  freq_tables[[as.character(chr)]] <-
    tibble(chr = chr,
           pos = as.integer(site[, 2]),
           ref = site[, 3],
           alt = site[, 4]) %>%
    bind_cols(as_tibble(freq) %>% rename_with(~ paste0("freq_", .x)),
              as_tibble(n)    %>% rename_with(~ paste0("n_",    .x)))

  # per-site FST for every pair of populations
  pairs <- combn(colnames(freq), 2, simplify = FALSE)
  parts <- lapply(pairs, function(p) pair_parts(freq[, p[1]], freq[, p[2]]))
  names(parts) <- map_chr(pairs, ~ pair_key(.x[1], .x[2]))

  num <- sapply(parts, `[[`, "num")
  den <- sapply(parts, `[[`, "den")

  fst <- num / den

  fst_tables[[as.character(chr)]] <-
    tibble(chr = chr, pos = as.integer(site[, 2])) %>%
    bind_cols(as_tibble(fst))

  chrom_sums[[as.character(chr)]] <-
    tibble(chr     = chr,
           pair    = colnames(num),
           num     = colSums(num, na.rm = TRUE),
           den     = colSums(den, na.rm = TRUE),
           n_sites = colSums(!is.na(fst)))
}

freq_per_site <- bind_rows(freq_tables)
fst_per_site  <- bind_rows(fst_tables)
per_chrom     <- bind_rows(chrom_sums)


fst_pairwise <- per_chrom %>%
  group_by(pair) %>%
  summarise(fst     = sum(num) / sum(den),
            se      = jackknife_se(num, den),
            n_sites = sum(n_sites),
            .groups = "drop") %>%
  separate_wider_delim(pair, "__", names = c("pop1", "pop2"))

all_pops   <- unique(c(fst_pairwise$pop1, fst_pairwise$pop2))
fst_matrix <- matrix(0, length(all_pops), length(all_pops),
                     dimnames = list(all_pops, all_pops))

for (i in seq_len(nrow(fst_pairwise))) {
  a <- fst_pairwise$pop1[i]
  b <- fst_pairwise$pop2[i]
  fst_matrix[a, b] <- fst_pairwise$fst[i]
  fst_matrix[b, a] <- fst_pairwise$fst[i]
}


#make subdirs for output
dir.create(output_dir, recursive = TRUE, showWarnings = FALSE)

write_tsv(freq_per_site, file.path(output_dir, "freq_per_site.tsv.gz"))
write_tsv(fst_per_site,  file.path(output_dir, "fst_per_site.tsv.gz"))
write_tsv(per_chrom,     file.path(output_dir, "fst_per_chrom.tsv"))
write_tsv(fst_pairwise,  file.path(output_dir, "fst_pairwise.tsv"))
write.table(fst_matrix,  file.path(output_dir, "fst_matrix.tsv"), sep = "\t", quote = FALSE)