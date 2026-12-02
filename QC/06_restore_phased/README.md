# 06 · Restore phased genotypes

Recover the original phased calls from step 02 at the exact sites retained in step 05. Check alleles, step 04 sample order and complete phased diploid calls for both cohorts.

From the repository root on Pelle, set `run` to the private QC run directory.
This submits chromosomes 1–22. Add `--array=7` to rerun only chromosome 7.

```bash
logs="$run/06_restore_phased/output/logs"
mkdir -p "$logs"
sbatch --output="$logs/%A_%a.log" QC/06_restore_phased/restore_phased.sbatch "$run"
```

**Output** in `$run/06_restore_phased/output/chrN/` — Target and reference phased VCFs for SparsePainter, before LD pruning.
