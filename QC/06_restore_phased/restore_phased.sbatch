#!/bin/bash
#SBATCH -A uppmax2026-1-301
#SBATCH -p pelle
#SBATCH --array=1-22
#SBATCH -c 1
#SBATCH --mem=4G
#SBATCH -t 00:45:00

set -eo pipefail
module load BCFtools/1.23.1-GCC-15.2.0

chr=${SLURM_ARRAY_TASK_ID:?Submit this script through QC/submit.sh}
qc=${1:?Pass the QC output directory}
source="$qc/02_snp_filter/output/chr$chr"
samples="$qc/04_shared_maf/output/chr$chr"
masked="$qc/05_transversions/output/chr$chr/joint.transversions.bcf"
out="$qc/06_restore_phased/output/chr$chr"

mkdir -p "$out"
work=$(mktemp -d "$out/.restore.XXXXXX")
trap 'rm -rf -- "$work"' EXIT
cd "$work"

key='%CHROM\t%POS\t%REF\t%ALT\n'
bcftools query -f "$key" "$masked" > sites.tsv
[[ -s sites.tsv ]]

for cohort in ref target; do
    vcf="$cohort.$chr.phased.vcf.gz"
    bcftools isec -n=2 -c none -w2 -Ou "$masked" "$source/$cohort.SNPonly.bcf" |
        bcftools view -S "$samples/$cohort.samples" -Ou |
        bcftools annotate -x INFO,FORMAT -Oz --write-index=csi -o "$vcf"

    bcftools query -l "$vcf" | cmp "$samples/$cohort.samples" -
    bcftools query -f "$key" "$vcf" | cmp sites.tsv -
    bcftools query -f '[%GT\t]\n' "$vcf" |
        awk -v file="$vcf" '$0 !~ /^([01][|][01]\t)+$/ {
            print file ": unphased or missing genotype at record " NR > "/dev/stderr"
            exit 1
        }'
done

mv -- *.vcf.gz *.vcf.gz.csi "$out/"
