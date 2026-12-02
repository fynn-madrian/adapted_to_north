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

repo=${2:?Pass the repository path}
data=/gorilla/proj/northadapt/data
inputs="$repo/QC/01_pick_cohort/inputs"
out="$qc/01_pick_cohort/output/chr$chr"
mkdir -p "$out"
cd "$out"

cat "$inputs/remove_ids.txt" "$repo/QC/00_relatedness/output/exclude_target_ids.txt" |
    sort -u > exclude_target.txt

bcftools view -r "$chr" -S ^exclude_target.txt -Ob --write-index=csi \
    -o target.cohort.bcf "$data/target/raw/merge_ibd.vcf.gz"

bcftools view -r "$chr" -S "$inputs/keep_samples.txt" -Ob --write-index=csi \
    -o ref.cohort.bcf "$data/reference/raw/$chr.neo_impute_ph.vcf.gz"

printf 'chromosome\treference_samples\ttarget_samples\n%s\t%s\t%s\n' "$chr" \
    "$(bcftools query -l ref.cohort.bcf | wc -l)" \
    "$(bcftools query -l target.cohort.bcf | wc -l)" > counts.tsv
