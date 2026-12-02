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

in="$qc/02_snp_filter/output/chr$chr"
out="$qc/03_mask_gp/output/chr$chr"
mkdir -p "$out"
cd "$out"

mask() {
    bcftools view -r "$chr" -Ou "$1" |
        bcftools filter -S . -e 'SMAX(FMT/GP) < 0.95' -Ou |
        bcftools +fill-tags -Ou -- -t F_MISSING |
        bcftools view -i 'F_MISSING <= 0.10' -Ob --write-index=csi -o "$2"
}

mask "$in/ref.SNPonly.bcf" ref.masked.bcf
mask "$in/target.SNPonly.bcf" target.masked.bcf

printf 'chromosome\treference\ttarget\n%s\t%s\t%s\n' "$chr" \
    "$(bcftools index -n ref.masked.bcf)" \
    "$(bcftools index -n target.masked.bcf)" > counts.tsv
