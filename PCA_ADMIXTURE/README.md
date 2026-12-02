# PCA and ADMIXTURE

From the repository root on Pelle, set `run` to the absolute path printed by
`QC/run.sh`. Once QC step 05 has finished:

```bash
mkdir -p "$run/PCA_ADMIXTURE/logs"
pca=$(sbatch --parsable --output="$run/PCA_ADMIXTURE/logs/pca_%j.log" PCA_ADMIXTURE/01_pca/pca.sbatch "$run")
sbatch --dependency="afterok:${pca%%;*}" --output="$run/PCA_ADMIXTURE/logs/admixture_%A_%a.log" PCA_ADMIXTURE/02_admixture/admixture.sbatch "$run"
```

- [01 PCA](01_pca/README.md) uses masked step 05 genotypes. It LD-prunes the joint panel with
  `--indep-pairwise 50 10 0.1`, then runs joint and target-only PCA on the same
  pruned SNPs. Find the PLINK files, plots, and counts in `01_pca/output/`.
- [02 ADMIXTURE](02_admixture/README.md) uses those same PLINK files for K = 1–6 with seed 1 and
  five-fold cross-validation. Find the estimates, plots, and CV errors in the
  logs and files under `02_admixture/output/K*/`. To run only K = 4, add
  `--array=4` to the ADMIXTURE submission.

Both plotting scripts use the shared cohort labels at
`/gorilla/proj/northadapt/data/target/target_cohorts.tsv`. Outputs go under
`$run/PCA_ADMIXTURE/`.
