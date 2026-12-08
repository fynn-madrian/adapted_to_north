library(tidyverse)
library(vcfR)

focal <- "PWC"
sister <- "FBC"
outgroup <- "Farmer_Iran"

window_size <- 20   # SNPs per window for the windowed PBS

base_dir <- "/gorilla/proj/northadapt/data"
output_dir <- "statistical_analysis/output/pbs"

ref_path <- function(chr) {
  file.path(base_dir, "reference/filtered_261207", paste0("chr", chr),
            paste0("ref.downsampled.", chr, ".vcf.gz"))
}

target_path <- function(chr) {
  file.path(base_dir, "target/filtered_261207", paste0("chr", chr),
            paste0("target.phased.", chr, ".vcf.gz"))
}

chromosomes <- 1:22

ref_groups <- read_tsv("inputs/reference/reference_groups.tsv", show_col_types = FALSE) %>%
  select(sample_id = sample, group) %>%
  distinct()

target_groups <- read_tsv("inputs/target/target_cohorts_adjusted.tsv", show_col_types = FALSE) %>%
  select(sample_id = sample, group) %>%
  distinct()

all_pops <- c(unique(ref_groups$group), unique(target_groups$group))

group_freq <- function(vcf, groups) {
  gt <- extract.gt(vcf, element = "GT")

  alt_count <- matrix(str_count(gt, "1"),    nrow(gt), dimnames = dimnames(gt))
  n_alleles <- matrix(str_count(gt, "[01]"), nrow(gt), dimnames = dimnames(gt))

  freq <- sapply(unique(groups$group), function(g) {
    samples <- intersect(groups$sample_id[groups$group == g], colnames(gt))
    if (length(samples) == 0) stop("No samples from group ", g, " found in VCF")
    rowSums(alt_count[, samples, drop = FALSE], na.rm = TRUE) /
      rowSums(n_alleles[, samples, drop = FALSE], na.rm = TRUE)
  })

  rownames(freq) <- paste(getCHROM(vcf), getPOS(vcf), getREF(vcf), getALT(vcf), sep = ":")
  freq
}

# Per-site FST numerator and denominator for one pair
pair_parts <- function(p1, p2) {
  p_bar <- (p1 + p2) / 2
  H_T   <- 2 * p_bar * (1 - p_bar)
  H_S   <- (2 * p1 * (1 - p1) + 2 * p2 * (1 - p2)) / 2
  list(num = H_T - H_S, den = H_T)
}

fst_from_parts <- function(num, den) {
  ifelse(den > 0, num / den, 0)
}

branch_length <- function(fst) {
  -log(1 - pmin(fst, 0.999))
}

pbs_from_fst <- function(fst_fs, fst_fo, fst_so) {
  (branch_length(fst_fs) + branch_length(fst_fo) - branch_length(fst_so)) / 2
}


per_site <- map_dfr(chromosomes, function(chr) {
  ref_vcf    <- read.vcfR(ref_path(chr),    verbose = FALSE)
  target_vcf <- read.vcfR(target_path(chr), verbose = FALSE)

  ref_freq    <- group_freq(ref_vcf, ref_groups)
  target_freq <- group_freq(target_vcf, target_groups)
  rm(ref_vcf, target_vcf)

  common <- intersect(rownames(ref_freq), rownames(target_freq))
  freq   <- cbind(ref_freq[common, , drop = FALSE],
                  target_freq[common, , drop = FALSE])
  freq   <- freq[, c(focal, sister, outgroup)]

  fs <- pair_parts(freq[, focal],  freq[, sister])
  fo <- pair_parts(freq[, focal],  freq[, outgroup])
  so <- pair_parts(freq[, sister], freq[, outgroup])

  site_id <- str_split_fixed(rownames(freq), ":", 4)
  message("chr", chr, ": ", nrow(freq), " sites")

  tibble(chr    = chr,
         pos    = as.integer(site_id[, 2]),
         num_fs = fs$num, den_fs = fs$den,
         num_fo = fo$num, den_fo = fo$den,
         num_so = so$num, den_so = so$den)
}) %>%
  # drop sites with missing data in any of the three groups,
  # and sites monomorphic across all three
  filter(!is.na(den_fs), !is.na(den_fo), !is.na(den_so)) %>%
  filter(den_fs > 0 | den_fo > 0 | den_so > 0)


pbs_sites <- per_site %>%
  mutate(fst_fs = fst_from_parts(num_fs, den_fs),
         fst_fo = fst_from_parts(num_fo, den_fo),
         fst_so = fst_from_parts(num_so, den_so),
         pbs    = pbs_from_fst(fst_fs, fst_fo, fst_so)) %>%
  select(chr, pos, fst_fs, fst_fo, fst_so, pbs) %>%
  arrange(-pbs)


pbs_windows <- per_site %>%
  group_by(chr) %>%
  mutate(window = (row_number() - 1) %/% window_size) %>%
  group_by(chr, window) %>%
  summarise(start   = min(pos),
            end     = max(pos),
            n_sites = n(),
            fst_fs  = fst_from_parts(sum(num_fs), sum(den_fs)),
            fst_fo  = fst_from_parts(sum(num_fo), sum(den_fo)),
            fst_so  = fst_from_parts(sum(num_so), sum(den_so)),
            .groups = "drop") %>%
  filter(n_sites == window_size) %>%          # drop short last windows
  mutate(pbs = pbs_from_fst(fst_fs, fst_fo, fst_so)) %>%
  arrange(-pbs)


dir.create(output_dir, recursive = TRUE, showWarnings = FALSE)

trio_name <- paste(focal, sister, outgroup, sep = "_")

write_tsv(pbs_sites,  file.path(output_dir, paste0("pbs_sites_",   trio_name, ".tsv")))
write_tsv(pbs_windows, file.path(output_dir, paste0("pbs_windows_", trio_name, ".tsv")))