# PCA

After QC step 05, combine masked genotypes across chromosomes 1–22. LD-prune the joint panel in 50-variant windows, shifting by 10 variants with an r² threshold of 0.1. Compute 10 PCs for the joint and target-only panels using the same retained SNPs (8 threads).

From the repository root on Pelle, set `run` to the private QC run directory.

```bash
logs="$run/PCA_ADMIXTURE/logs"
mkdir -p "$logs"
sbatch --output="$logs/pca_%j.log" PCA_ADMIXTURE/01_pca/pca.sbatch "$run"
```

Pruned PLINK panels, eigenvectors, eigenvalues, plots and counts are in `$run/PCA_ADMIXTURE/01_pca/output/`.
