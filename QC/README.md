# QC pipeline

From the repository root on Pelle, run `bash QC/run.sh`. It submits steps
01–06 in order using the shared data under `/gorilla/proj/northadapt/data/`.
It prints the private run folder, where each step writes to its own `output/`.

| Step | What it does |
| --- | --- |
| [00 Relatedness](00_relatedness/README.md) | KING results and target exclusions. Step 01 uses the existing exclusion list. |
| [01 Pick cohorts](01_pick_cohort/) | Subset the raw VCFs using the [cohort lists](01_pick_cohort/inputs/) and the KING exclusions. |
| [02 Filter SNPs](02_snp_filter/) | Keep biallelic SNPs and apply the INFO cutoff and reference filters. |
| [03 Mask GP](03_mask_gp/) | Mask calls with GP below 0.95 and keep SNPs with at least 90% call rate in each cohort. |
| [04 Filter shared SNPs and MAF](04_shared_maf/) | Match loci and alleles across cohorts and keep joint MAF ≥ 1% using masked calls. |
| [05 Keep transversions](05_transversions/) | Write the masked VCFs for PCA and ADMIXTURE. |
| [06 Restore phased calls](06_restore_phased/) | Get the original phased calls from step 02 at the SNPs kept in step 05. |
