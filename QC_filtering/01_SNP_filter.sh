#!/bin/bash
#SBATCH -A uppmax2026-1-301
#SBATCH -J SNP_filtering
#SBATCH -t 12:00:00
#SBATCH --mail-type=ALL
#SBATCH -n 4

set -euo pipefail
module load BCFtools/1.23.1-GCC-15.2.0

REF=/gorilla/proj/northadapt/data/fynn/reference/00_individuals
TARGET=/gorilla/proj/northadapt/data/fynn/target/00_individuals/target_filtered.vcf.gz
REF_OUT=/gorilla/proj/northadapt/data/fynn/reference
TARGET_OUT=/gorilla/proj/northadapt/data/fynn/target

THREADS=4
GP_MIN=0.95
MISS_MAX=0.10


gp_site_filter() {
    local in=$1 out=$2
    local sites=${out%.vcf.gz}.gp_sites.txt

    bcftools filter -S . -e "SMAX(FMT/GP) < $GP_MIN" -Ou $in \
        | bcftools +fill-tags -Ou -- -t F_MISSING \
        | bcftools query -i "F_MISSING <= $MISS_MAX" -f '%CHROM\t%POS\n' > $sites

    bcftools view --threads $THREADS -T $sites -Oz -o $out $in
    bcftools index -t $out
    echo "  $(bcftools index -n $in) -> $(bcftools index -n $out) sites after GP filter"
}

# TARGET
# biallelic SNPs, INFO (all 1 in target, kept for consistency), GP site filter
# mkdir -p $TARGET_OUT/01_SNP_filter
# T_SNP=$TARGET_OUT/01_SNP_filter/target.SNPonly.vcf.gz
# T_OUT=$TARGET_OUT/01_SNP_filter/target.SNPfilter.vcf.gz

# echo "Processing target"
# bcftools view --threads $THREADS \
#     -m2 -M2 -v snps \
#     -e 'INFO/INFO < 0.8' \
#     -Oz -o $T_SNP \
#     $TARGET
# bcftools index -t $T_SNP
# gp_site_filter $T_SNP $T_OUT

# REF
# only individuals in noflag.inds.txt, biallelic SNPs, 1000G mask, INFO, GP site filter
mkdir -p $REF_OUT/01_SNP_filter
for f in $REF/*.filtered.vcf.gz; do
    CHROM=$(basename $f .filtered.vcf.gz)
    R_SNP=$REF_OUT/01_SNP_filter/$CHROM.SNPonly.vcf.gz
    R_OUT=$REF_OUT/01_SNP_filter/$CHROM.SNPfilter.vcf.gz

    echo "Processing reference chr$CHROM"
    bcftools view --threads $THREADS \
        -S /gorilla/proj/northadapt/data/reference/raw/noflag.inds.txt -m2 -M2 -v snps -i 'MASK_1000G=1 & INFO >= 0.8' \
        --force-samples \
        -Oz -o $R_SNP \
        $f
    bcftools index -t $R_SNP
    gp_site_filter $R_SNP $R_OUT
done