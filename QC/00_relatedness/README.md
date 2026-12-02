# Target KING results

From the repository root on Pelle, set `run` to a private QC run directory. To
recompute the pairwise estimates from the existing 92,862-marker panel, run

```bash
sbatch QC/00_relatedness/relatedness.sbatch "$run"
```

PLINK 2 uses `--double-id --make-king-table` with four threads and writes
`$run/00_relatedness/output/king.kin0`. Step 01 uses the reviewed exclusion list.

The review used a KING kinship threshold of 0.0442 and supporting evidence. [Exclusion decisions and sources](exclusion_review.md)
