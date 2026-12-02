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

in="$qc/04_shared_maf/output/chr$chr"
out="$qc/05_transversions/output/chr$chr"
mkdir -p "$out"
cd "$out"

bcftools view \
    -e '(REF="C" && ALT="T") || (REF="T" && ALT="C") || (REF="G" && ALT="A") || (REF="A" && ALT="G")' \
    -Ob --write-index=csi -o joint.transversions.bcf "$in/joint.maf.bcf"

for cohort in ref target; do
    bcftools view -S "$in/$cohort.samples" -Oz --write-index=csi \
        -o "$cohort.$chr.transversion.vcf.gz" joint.transversions.bcf
done

printf 'chromosome\ttransversions\n%s\t%s\n' "$chr" \
    "$(bcftools index -n joint.transversions.bcf)" > counts.tsv
