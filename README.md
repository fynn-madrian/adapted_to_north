# Adapted to the North

## 1. QC Filtering

| Step | What it does |
| --- | --- |
| [00 Relatedness](QC/00_relatedness/README.md) | KING review and target exclusions. |
| [01 Pick cohorts](QC/01_pick_cohort/) | Apply target exclusions and the reference keep list. |
| [02 Filter SNPs](QC/02_snp_filter/) | Keep biallelic SNPs and apply the INFO and reference filters. |
| [03 Mask GP](QC/03_mask_gp/) | Mask GP below 0.95 and keep SNPs with at least 90% call rate in each cohort. |
| [04 Filter shared SNPs and MAF](QC/04_shared_maf/) | Match SNPs across cohorts and keep joint MAF ≥ 1% using masked calls. |
| [05 Keep transversions](QC/05_transversions/) | Write the masked panels for PCA and ADMIXTURE. |
| [06 Restore phased calls](QC/06_restore_phased/) | Retrieve the original phased calls at the retained SNPs for SparsePainter. |

Run `bash QC/run.sh` from the repo root on Pelle to submit steps 01–06 in
order. The script prints the private run directory, referred to below as
`$run`. Each step writes its files and Slurm logs to its own `output/` folder.

### Step 00 — Target relatedness of individuals (KING)

KING estimates pairwise kinship for 198 targets using 92,862 markers from an
earlier QC run. Step 01 uses the existing exclusion list. Rerun KING separately
when reviewing those exclusions.

**Input**

- Shared KING marker panel under `/gorilla/proj/northadapt/data/target/filtered_261123/02_related_filter/king_markers/`

**Output**

- [Pairwise results](QC/00_relatedness/output/qc_kinship.kin0)
- [42 proposed exclusions](QC/00_relatedness/output/exclude_target_ids.txt)
- [Review methods and supporting evidence](QC/00_relatedness/README.md)

### Step 01 — Pick cohorts

Removes targets on the metadata and KING exclusion lists and keeps reference
samples on the reference keep list.

**Input**

- Raw target data at `/gorilla/proj/northadapt/data/target/raw/merge_ibd.vcf.gz`
- Raw reference data at `/gorilla/proj/northadapt/data/reference/raw/`
- [Cohort lists](QC/01_pick_cohort/inputs/) and the KING exclusions from step 00

**Output**

- Target and reference BCFs and sample counts in `$run/01_pick_cohort/output/chrN/`

### Step 02 — SNP filter

Keeps biallelic SNPs and applies the INFO cutoff of 0.80. The reference also
uses the no-flag sample list and the 1000 Genomes mask.

**Input**

- Target and reference BCFs from step 01
- `/gorilla/proj/northadapt/data/reference/raw/noflag.inds.txt`

**Output**

- Target and reference SNP-only BCFs with original genotypes in `$run/02_snp_filter/output/chrN/`

### Step 03 — GP masking and call rate

Sets calls with GP below 0.95 to missing. Keeps SNPs with at least 90% call
rate after masking in each cohort.

**Input**

- Target and reference SNP-only BCFs from step 02

**Output**

- Masked target and reference BCFs in `$run/03_mask_gp/output/chrN/`

### Step 04 — Filter shared SNPs and MAF

Matches target and reference SNPs by chromosome, position, REF and ALT.
Calculates joint MAF from the remaining genotype calls and keeps SNPs with
MAF ≥ 1%.

**Input**

- Masked target and reference BCFs from step 03

**Output**

- Joint MAF-filtered BCF and cohort sample lists in `$run/04_shared_maf/output/chrN/`

### Step 05 — Transversion filter

Removes transitions and splits the masked panel into target and reference
files for PCA and ADMIXTURE.

**Input**

- Joint MAF-filtered BCF and cohort sample lists from step 04

**Output**

- Joint BCF and masked target and reference VCFs in `$run/05_transversions/output/chrN/`

### Step 06 — Restore phased calls

Retrieves the original phased calls at the exact SNPs retained in step 05.
These VCFs are the inputs for SparsePainter preparation.

**Input**

- Original calls from step 02, cohort sample lists from step 04 and retained SNPs from step 05

**Output**

- Phased target and reference VCFs in `$run/06_restore_phased/output/chrN/`

## 2. PCA and ADMIXTURE

Once QC step 05 has finished, set `run` to the private directory printed by
`QC/run.sh`, then submit from the repo root:

```bash
mkdir -p "$run/PCA_ADMIXTURE/logs"
pca=$(sbatch --parsable --output="$run/PCA_ADMIXTURE/logs/pca_%j.log" \
    PCA_ADMIXTURE/01_pca/pca.sbatch "$run")
sbatch --dependency="afterok:${pca%%;*}" \
    --output="$run/PCA_ADMIXTURE/logs/admixture_%A_%a.log" \
    PCA_ADMIXTURE/02_admixture/admixture.sbatch "$run"
```

### Step 01 — PCA

LD-prunes the joint masked panel and fits joint and target-only PCA on the
same SNPs.

**Input**

- Masked joint panel from QC step 05 and target sample list from QC step 04

**Output**

- Pruned PLINK files, sample and SNP counts, and PCA plots in `$run/PCA_ADMIXTURE/01_pca/output/`

### Step 02 — ADMIXTURE

Fits K = 1–6 for the joint and target-only panels with seed 1 and five-fold
cross-validation.

**Input**

- Joint and target-only PLINK files from the PCA step

**Output**

- ADMIXTURE estimates, CV logs and plots in `$run/PCA_ADMIXTURE/02_admixture/output/K*/`
