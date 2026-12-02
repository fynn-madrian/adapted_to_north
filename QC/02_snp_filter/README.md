# 02 · Filter SNPs

From step 01, keep biallelic SNPs. Drop target records with INFO below 0.80. For the reference, use the no-flag sample list and require INFO ≥ 0.80 and `MASK_1000G=1`.

From the repository root on Pelle, set `run` to the private QC run directory.
This submits chromosomes 1–22. Add `--array=7` to rerun only chromosome 7.

```bash
logs="$run/02_snp_filter/output/logs"
mkdir -p "$logs"
sbatch --output="$logs/%A_%a.log" QC/02_snp_filter/filter_snps.sbatch "$run"
```

**Output** in `$run/02_snp_filter/output/chrN/` — Target and reference BCFs with original genotype calls.
