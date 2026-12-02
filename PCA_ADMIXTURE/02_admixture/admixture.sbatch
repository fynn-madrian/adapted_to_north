#!/bin/bash
#SBATCH -A uppmax2026-1-301
#SBATCH -p pelle
#SBATCH -J admixture
#SBATCH --array=1-6
#SBATCH -c 4
#SBATCH --mem=8G
#SBATCH -t 01:00:00

set -eo pipefail
module load ADMIXTURE/1.4.0-x86_64

run=${1:?Pass the QC run directory}
k=${SLURM_ARRAY_TASK_ID:?Submit as a Slurm array with K from 1 to 6}
pca="$run/PCA_ADMIXTURE/01_pca/output"
out="$run/PCA_ADMIXTURE/02_admixture/output/K$k"
plot="$SLURM_SUBMIT_DIR/PCA_ADMIXTURE/02_admixture/plot_admixture.R"
mkdir -p "$out"
cd "$out"

for panel in joint target_only; do
    admixture --seed=1 --cv=5 -j4 "$pca/$panel.bed" "$k" > "$panel.log"
    /usr/bin/Rscript "$plot" "$pca/$panel" "$pca/target.samples" "$k"
done
