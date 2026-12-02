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

in="$qc/01_pick_cohort/output/chr$chr"
out="$qc/02_snp_filter/output/chr$chr"
noflag=/gorilla/proj/northadapt/data/reference/raw/noflag.inds.txt
mkdir -p "$out"
cd "$out"

bcftools view -m2 -M2 -v snps -e 'INFO/INFO < 0.8' -Ob --write-index=csi \
    -o target.SNPonly.bcf "$in/target.cohort.bcf"

bcftools view -S "$noflag" --force-samples -m2 -M2 -v snps \
    -i 'INFO/MASK_1000G=1 && INFO/INFO >= 0.8' -Ob --write-index=csi \
    -o ref.SNPonly.bcf "$in/ref.cohort.bcf"

printf 'chromosome\treference_snps\ttarget_snps\n%s\t%s\t%s\n' "$chr" \
    "$(bcftools index -n ref.SNPonly.bcf)" \
    "$(bcftools index -n target.SNPonly.bcf)" > counts.tsv
