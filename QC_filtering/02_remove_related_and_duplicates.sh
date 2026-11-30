#!/bin/bash
#SBATCH -A uppmax2026-1-301
#SBATCH -J remove_related
#SBATCH -t 12:00:00
#SBATCH -n 8
#SBATCH --mail-type=ALL

set -euo pipefail
module load BCFtools/1.23.1-GCC-15.2.0

base=/gorilla/proj/northadapt/data/fynn
target_out=$base/target/02_remove_related
ref_out=$base/reference/02_remove_related

target_in=$base/target/01_SNP_filter/target.SNPfilter.vcf.gz
ref_in=$base/reference/01_SNP_filter
#$CHR.SNPfilter.vcf.gz

# bcftools view \
#     -S ^/home/fynn/adapted_to_north/QC_filtering/king_results/exclude_target_ids.txt \
#     -Oz -o $target_out/target_filtered.vcf.gz \
#     $target_in

# bcftools index -t $target_out/target_filtered.vcf.gz


#from reference, remove determined duplicates and only keep groups ['HG_EuropeW', 'HG_EuropeE', 'Nomad_Steppe_early', 'Farmer_Iran']

for f in "$ref_in"/*.SNPfilter.vcf.gz; do
    CHROM=$(basename "$f" .SNPfilter.vcf.gz)
    bcftools view \
        -S /home/fynn/adapted_to_north/QC_filtering/keep_samples.txt \
        -Oz -o "$ref_out/$CHROM.filtered.vcf.gz" \
        "$f"
    bcftools index -f -t "$ref_out/$CHROM.filtered.vcf.gz"
done