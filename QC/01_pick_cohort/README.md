# 01 · Select cohorts

Read the raw target and reference VCFs. Remove targets listed in either the metadata or reviewed KING exclusions and keep the reference IDs in the donor-group table. The example run retained 156 targets and 182 reference individuals.

From the repository root on Pelle, set `run` to the private QC run directory.
This submits chromosomes 1–22. Add `--array=7` to rerun only chromosome 7.

```bash
logs="$run/01_pick_cohort/output/logs"
mkdir -p "$logs"
sbatch --output="$logs/%A_%a.log" QC/01_pick_cohort/pick_cohort.sbatch "$run" "$PWD"
```

**Output** in `$run/01_pick_cohort/output/chrN/` — Target and reference cohort BCFs and sample counts.
