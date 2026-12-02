# 05 · Keep transversions

From step 04, remove A↔G and C↔T substitutions. Keep the masked calls and split the joint panel by cohort.

From the repository root on Pelle, set `run` to the private QC run directory.
This submits chromosomes 1–22. Add `--array=7` to rerun only chromosome 7.

```bash
logs="$run/05_transversions/output/logs"
mkdir -p "$logs"
sbatch --output="$logs/%A_%a.log" QC/05_transversions/transversions.sbatch "$run"
```

**Output** in `$run/05_transversions/output/chrN/` — Joint BCF for PCA and ADMIXTURE preparation, plus target and reference VCFs.
