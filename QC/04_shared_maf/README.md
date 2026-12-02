# 04 · Filter shared SNPs by allele frequency

Match step 03 SNPs across cohorts by chromosome, position, REF and ALT. Calculate minor allele frequency from the combined masked calls and keep SNPs with joint MAF ≥ 1%.

From the repository root on Pelle, set `run` to the private QC run directory.
This submits chromosomes 1–22. Add `--array=7` to rerun only chromosome 7.

```bash
logs="$run/04_shared_maf/output/logs"
mkdir -p "$logs"
sbatch --output="$logs/%A_%a.log" QC/04_shared_maf/shared_maf.sbatch "$run"
```

**Output** in `$run/04_shared_maf/output/chrN/` — Joint MAF-filtered BCF and ordered sample lists for both cohorts.
