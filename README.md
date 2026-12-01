# Adapted to the North

## 1. QC Filtering

### Target relatedness of individuals (KING)

Run `sbatch QC_filtering/related_filter.sh` from the repo root.

The shared folder is `/gorilla/proj/northadapt/data/target/filtered/03_related_filter/`. KING reads `king_markers/markers.vcf.gz` (198 targets, 92,862 phased markers) and writes `king_<jobid>.kin0` there.

- [Pairwise results](QC_filtering/king_results/qc_kinship.kin0)
- [42 proposed exclusions](QC_filtering/king_results/exclude_target_ids.txt)
- [Papers and supplementary materials](QC_filtering/king_results/README.md#papers-and-supplementary-materials)

### Step 00: Pick cohorts

Run sbatch `QC_filtering/00_pick_cohorts.sh` from repo root.

- Removes individuals originally in the target data that lacks meta data information. 
- Removes individuals from the refernce data if they are also in the target data. 
- Keep only the target individuals that are in the population groups HG_EuropeW, HG_EuropeE, Nomad_Steppe_early or Farmer_Iran. 

**Input:** 
- Raw target data: `/proj/northadapt/data/target/raw/merge_ibd.vcf.gz`
- Raw ref data in `/gorilla/proj/northadapt/data/reference/raw/`
- remove_ids `/adapted_to_north/remove_ids.txt`
- king_ids (from relatedness analysis) `/adapted_to_north/QC_filtering/king_results/exclude_target_ids.txt`
- keep_ref (from relatedness analysis) `/home/fynn/adapted_to_north/QC_filtering/keep_samples.txt`

**Output:**
- results in `/proj/northadapt/data/target/filtered_261201/00_individuals/` and `/proj/northadapt/data/reference/filtered_261201/00_individuals/`

### Step 01: SNP filter 

Run `QC_filtering/01_SNP_filter.sh` from repo root. 

Filters target and reference data on SNP quality. Reference and target data is filtered on bialleic SNPs, `INFO >= 0.8` and the reference is additionally filtered on `MASK_1000G=1`. The target data is masked based on the ratio of overall genotype posterior probability (GP). If more than 10% (`MISS_MAX=0.10`) of the individuals have a GP of 95% (`GP_MIN=0.95`) for a specific SNP, the SNP is removed from the target dataset. 

**Input:** 
- Target `/proj/northadapt/data/target/filtered_261201/00_individuals/target_filtered.vcf.gz`
- Reference `/proj/northadapt/data/reference/filtered_261201/00_individuals/`

**Output:**
- `/proj/northadapt/data/target/filtered_261201/01_SNP_filter/`
- `/proj/northadapt/data/reference/filtered_261201/01_SNP_filter/`

### Step 02: MAF filtering of SNPs

Run `sbatch /QC_filtering/02_MAF_filter.sh` from the repo root.

Merges reference and target dataset for each chromosome in parallell, removes SNP sites not found in both and applies filter of `MAF >= 0.01` on the remaining SNPs. This is done in 5 steps: 
1. Creates temporary folders per chromosome. 
2. Keeps only sites with identical positions (REF & ALT) in both files. Writes sites in same order in both files. Potentially swapped alleles are dropped here (no swapped alleles in raw data, checked previously). 
3. Merges the target and reference files and strips the `INFO` and `FORMAT` fields, leaving `GT`. Recomputes `AN`, `AC`, `AF` and `MAF` on merged data and filter on `MAF >= 0.01`. 
4. Seperates merged file into reference and target by sample name. The two files have identical SNPs. 
5. Writes a one line count table per chromosome and stops if outputs do not agree. 

**Input:**
- Target data `/proj/northadapt/data/target/filtered_261201/01_SNP_filter/target_filtered.vcf.gz`
- Reference data by chromosome from `/proj/northadapt/data/reference/filtered_261201/01_SNP_filter/`

**Output:**
- Tagret data by chromosome in `/proj/northadapt/data/target/filtered_261201/02_MAF_filter/`
- Reference data by chromosome in `/proj/northadapt/data/reference/filtered_261201/02_MAF_filter/`
- Count tables by chromosome `/proj/northadapt/data/target/filtered_261201/02_MAF_filter/counts_chr*.tsv`

### Step 03: Transversion filter 

Run `/QC_filtering/03_transversion_filter.sh` from the repo root. 

Removes all transition SNPs from the target and reference data. Done as the last filter because originally a sanity check, however, will proceed with only the transversions in downstream analysis. 

**Input:** 
- Target data by chromosome in `/proj/northadapt/data/target/filtered_261201/02_MAF_filter/`
- Reference data by chromosome in `/proj/northadapt/data/reference/filtered_261201/02_MAF_filter`

**Output:** 
- Target data by chromosome in `/proj/northadapt/data/target/filtered_261201/03_transversion_filter/`
- Reference data by chromosome in `/proj/northadapt/data/reference/filtered_261201/03_transversion_filter`
