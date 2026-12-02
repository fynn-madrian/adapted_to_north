#!/bin/bash
#SBATCH -A uppmax2026-1-301
#SBATCH -p pelle
#SBATCH --array=1-22
#SBATCH -c 4
#SBATCH --mem=10G
#SBATCH -t 03:00:00

set -eo pipefail
module load BCFtools/1.23.1-GCC-15.2.0

chr=${SLURM_ARRAY_TASK_ID:?Submit this script through QC/submit.sh}
qc=${1:?Pass the QC output directory}

in="$qc/03_mask_gp/output/chr$chr"
out="$qc/04_shared_maf/output/chr$chr"
mkdir -p "$out"
cd "$out"

bcftools isec -n=2 -c none -w1,2 -Ob -p shared \
    "$in/ref.masked.bcf" "$in/target.masked.bcf"

for cohort in ref target; do
    bcftools query -l "$in/$cohort.masked.bcf" > "$cohort.samples"
done

bcftools merge -m none -Ou shared/0000.bcf shared/0001.bcf |
    bcftools annotate -x INFO,FORMAT -Ou |
    bcftools +fill-tags -Ou -- -t AN,AC,AF,MAF |
    bcftools view -i 'MAF >= 0.01' -Ob --write-index=csi -o joint.maf.bcf

printf 'chromosome\tshared\tjoint_maf\n%s\t%s\t%s\n' "$chr" \
    "$(bcftools index -n shared/0000.bcf)" \
    "$(bcftools index -n joint.maf.bcf)" > counts.tsv
