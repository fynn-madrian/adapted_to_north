#!/bin/bash
#SBATCH -A uppmax2026-1-301
#SBATCH -J pick_individuals
#SBATCH -t 12:00:00
#SBATCH -n 8
#SBATCH --mail-type=ALL

set -euo pipefail
module load BCFtools/1.23.1-GCC-15.2.0

ref_in=/gorilla/proj/northadapt/data/reference/raw
target_in=/gorilla/proj/northadapt/data/target/raw/merge_ibd.vcf.gz
ref_out=/gorilla/proj/northadapt/data/fynn/reference/00_individuals
target_out=/gorilla/proj/northadapt/data/fynn/target/00_individuals

remove_ids=/home/fynn/adapted_to_north/remove_ids.txt
king_ids=/home/fynn/adapted_to_north/QC_filtering/king_results/exclude_target_ids.txt
keep_ref=/home/fynn/adapted_to_north/QC_filtering/keep_samples.txt

# Target: drop the union of both exclusion lists in one pass
exclude_all=$target_out/exclude_all_ids.txt
cat "$remove_ids" "$king_ids" | sort -u > "$exclude_all"

bcftools view \
    --threads 8 \
    -S ^"$exclude_all" \
    -Oz -o "$target_out/target_filtered.vcf.gz" \
    --write-index=tbi \
    "$target_in"

# Reference: remove duplicates, keep only HG_EuropeW, HG_EuropeE, Nomad_Steppe_early, Farmer_Iran
for f in "$ref_in"/*.neo_impute_ph.vcf.gz; do
    chrom=$(basename "$f" .neo_impute_ph.vcf.gz)
    bcftools view \
        --threads 8 \
        -S "$keep_ref" \
        -Oz -o "$ref_out/$chrom.filtered.vcf.gz" \
        --write-index=tbi \
        "$f"
done