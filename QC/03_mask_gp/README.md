# 03 · Mask uncertain genotypes

From step 02, set a genotype to missing when its highest genotype probability is below 0.95. In each cohort, keep sites with at most 10% missing calls after masking.

From the repository root on Pelle, set `run` to the private QC run directory.
This submits chromosomes 1–22. Add `--array=7` to rerun only chromosome 7.

```bash
logs="$run/03_mask_gp/output/logs"
mkdir -p "$logs"
sbatch --output="$logs/%A_%a.log" QC/03_mask_gp/mask_gp.sbatch "$run"
```

**Output** in `$run/03_mask_gp/output/chrN/` — Masked target and reference BCFs.
