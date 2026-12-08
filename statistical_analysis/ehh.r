library(tidyverse)
library(rehh)
options(bitmapType = "cairo")

pop      <- "PWC"
base_dir <- "/gorilla/proj/northadapt/data"
out_dir  <- "statistical_analysis/output/ehh"

dir.create(out_dir, showWarnings = FALSE)

ref_path <- function(chr) {
  file.path(base_dir, "reference/filtered_261207", paste0("chr", chr),
            paste0("ref.downsampled.", chr, ".vcf.gz"))
}

target_path <- function(chr) {
  file.path(base_dir, "target/filtered_261207", paste0("chr", chr),
            paste0("target.phased.", chr, ".vcf.gz"))
}

groups <- read_tsv("inputs/target/target_cohorts_adjusted.tsv",
                   show_col_types = FALSE) %>%
  dplyr::select(sample_id = sample, group) %>%
  distinct()

ids <- groups$sample_id[groups$group == pop]
message(pop, ": ", length(ids), " samples = ", 2 * length(ids), " haplotypes")

sample_file <- file.path(out_dir, paste0(pop, ".samples"))
writeLines(ids, sample_file)

pop_vcf <- function(chr) {
  out <- file.path(out_dir, sprintf("%s.chr%s.vcf.gz", pop, chr))
  if (!file.exists(out)) {
    status <- system2("bcftools",
                      c("view", "-S", sample_file,
                        "-m2", "-M2", "-v", "snps", "--min-ac", "1:minor",
                        "-Oz", "-o", out, target_path(chr)))
    if (status != 0) stop("bcftools failed on chr", chr)
  }
  out
}

ehh_at <- function(chr, pos, label) {
  hh <- data2haplohh(hap_file     = pop_vcf(chr),
                     polarize_vcf = FALSE,   # no AA field in these VCFs
                     vcf_reader   = "vcfR",
                     chr.name     = as.character(chr),
                     verbose      = FALSE)

  core <- which.min(abs(positions(hh) - pos))
  message(label, ": core SNP at ", positions(hh)[core],
          " (asked for ", pos, "), ", nmrk(hh), " markers on chr", chr)

  res <- calc_ehh(hh, mrk = core, polarized = FALSE, include_nhaplo = TRUE)

  png(file.path(out_dir, paste0("ehh_", label, ".png")),
      width = 1600, height = 1200, res = 200)
  plot(res, main = sprintf("EHH in %s, %s", pop, label))
  dev.off()

  write_tsv(as_tibble(res$ehh), file.path(out_dir, paste0("ehh_", label, ".tsv")))
  res
}

regions <- read_tsv("statistical_analysis/output/pbs/pbs_regions_PWC_FBC_Farmer_Iran.tsv", show_col_types = FALSE)

top <- head(regions, 5)
for (i in seq_len(nrow(top))) {
  r <- top[i, ]
  mid <- round((r$start + r$end) / 2)
  ehh_at(r$chr, mid, sprintf("chr%s_%.2fMb", r$chr, mid / 1e6))
}
