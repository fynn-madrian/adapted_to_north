#!/bin/bash
#SBATCH -A uppmax2026-1-301
#SBATCH -p pelle
#SBATCH -J pca
#SBATCH -c 8
#SBATCH --mem=12G
#SBATCH -t 02:00:00

set -eo pipefail

run=${1:?Pass the QC run directory}
plot="$SLURM_SUBMIT_DIR/PCA_ADMIXTURE/01_pca/plot_pca.R"
qc="$run/05_transversions/output"
samples="$run/04_shared_maf/output"
out="$run/PCA_ADMIXTURE/01_pca/output"
mkdir -p "$out"
cd "$out"

module load BCFtools/1.23.1-GCC-15.2.0
vcfs=()
for chr in {1..22}; do
    vcfs+=("$qc/chr$chr/joint.transversions.bcf")
    cmp "$samples/chr1/target.samples" "$samples/chr$chr/target.samples"
done
cp "$samples/chr1/target.samples" target.samples
awk '{print $1, $1}' target.samples > targets.keep
bcftools concat -Ob -o joint.bcf "${vcfs[@]}"

module purge
module load PLINK/2.0.0-a.6.20-gfbf-2024a
plink2 --bcf joint.bcf --double-id --set-all-var-ids '@:#:$r:$a' \
    --make-bed --threads 8 --memory 10000 --out unpruned
plink --bfile unpruned --indep-pairwise 50 10 0.1 --threads 8 --memory 10000 --out ld
plink --bfile unpruned --extract ld.prune.in --make-bed --pca 10 \
    --threads 8 --memory 10000 --out joint
plink --bfile joint --keep targets.keep --keep-allele-order --make-bed --pca 10 \
    --threads 8 --memory 10000 --out target_only

cmp joint.bim target_only.bim
diff <(sort target.samples) <(awk '{print $2}' target_only.fam | sort)
printf 'snps\tjoint_samples\ttarget_samples\n%s\t%s\t%s\n' \
    "$(wc -l < joint.bim)" "$(wc -l < joint.fam)" "$(wc -l < target_only.fam)" > counts.tsv

/usr/bin/Rscript "$plot" joint target.samples
/usr/bin/Rscript "$plot" target_only target.samples
