# ADMIXTURE

After the PCA job finishes, fit ADMIXTURE separately to its joint and target-only PLINK panels. Run K = 1–6 with seed 1, five-fold cross-validation and four threads. Add `--array=4` to fit only K = 4.

From the repository root on Pelle, set `run` to the private QC run directory.

```bash
logs="$run/PCA_ADMIXTURE/logs"
mkdir -p "$logs"
sbatch --output="$logs/admixture_%A_%a.log" PCA_ADMIXTURE/02_admixture/admixture.sbatch "$run"
```

Ancestry proportions, allele frequencies, CV logs and plots are in `$run/PCA_ADMIXTURE/02_admixture/output/K*/`.
