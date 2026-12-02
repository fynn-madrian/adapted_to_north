#!/bin/bash
#SBATCH -A uppmax2026-1-301
#SBATCH -p pelle
#SBATCH --array=1-22
#SBATCH -c 4
#SBATCH --mem=10G
#SBATCH -t 03:00:00

set -eo pipefail
module load BCFtools/1.23.1-GCC-15.2.0

chr=${SLURM_ARRAY_TASK_ID:?Submit this script through QC/run.sh}
run=${1:?Pass the QC run directory}

repo=${2:?Pass the repository path}
data=/gorilla/proj/northadapt/data
reference_groups="$data/reference/reference_groups.tsv"
metadata_exclusions="$data/target/metadata_exclusions.txt"
relatedness_exclusions="$data/target/relatedness_exclusions.txt"
[[ -f $reference_groups ]] || reference_groups="$repo/inputs/reference/reference_groups.tsv"
[[ -f $metadata_exclusions ]] || metadata_exclusions="$repo/inputs/target/metadata_exclusions.txt"
[[ -f $relatedness_exclusions ]] || relatedness_exclusions="$repo/QC/00_relatedness/output/exclude_target_ids.txt"

out="$run/01_pick_cohort/output/chr$chr"
mkdir -p "$out"
cd "$out"

sort -u "$metadata_exclusions" "$relatedness_exclusions" > exclude_target.txt
awk -F '\t' 'NR > 1 {print $1}' "$reference_groups" > reference.keep

bcftools view -r "$chr" -S ^exclude_target.txt -Ob --write-index=csi \
    -o target.cohort.bcf "$data/target/raw/merge_ibd.vcf.gz"

bcftools view -r "$chr" -S reference.keep -Ob --write-index=csi \
    -o ref.cohort.bcf "$data/reference/raw/$chr.neo_impute_ph.vcf.gz"

printf 'chromosome\treference_samples\ttarget_samples\n%s\t%s\t%s\n' "$chr" \
    "$(bcftools query -l ref.cohort.bcf | wc -l)" \
    "$(bcftools query -l target.cohort.bcf | wc -l)" > counts.tsv
