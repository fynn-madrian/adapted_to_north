#!/bin/bash
#SBATCH -A uppmax2026-1-301
#SBATCH -p pelle
#SBATCH --array=1-22
#SBATCH -c 4
#SBATCH --mem=10G
#SBATCH -t 01:00:00

set -eo pipefail
module load BCFtools/1.23.1-GCC-15.2.0


# original:
# HG_EuropeW: 30
# HG_EuropeE: 57
# Nomad_Steppe_early: 85
# Farmer_Iran: 10

# individuals to keep per population; populations not listed are kept whole
declare -A counts=(
    [HG_EuropeW]=30
    [HG_EuropeE]=30
    [Nomad_Steppe_early]=30
    [Farmer_Iran]=14
    [Anatolian_Neolithic]=8
)


chr=${SLURM_ARRAY_TASK_ID:?Submit with sbatch}
run=${1:?Pass the QC run directory}
root=${2:?Pass the repo root}

seed=127 # for reproducibility

groups="$root/inputs/reference/reference_groups.tsv"  # sample<TAB>population
in="$run/06_restore_phased/output/chr$chr"
out="$run/07_reference_downsample/output/chr$chr"

mkdir -p "$out"
work=$(mktemp -d "$out/.07.XXXXXX")
trap 'rm -rf -- "$work"' EXIT
cd "$work"

# reproducible byte stream for shuf, derived from a seed string
seeded() {
    openssl enc -aes-256-ctr -pass pass:"$1" -nosalt </dev/zero 2>/dev/null
}

# only downsample the reference panel, not the target panel
for cohort in ref; do
    vcf="$in/$cohort.$chr.phased.vcf.gz"
    [[ -s "$vcf" ]]

    # label each sample in the VCF with its population
    bcftools query -l "$vcf" | sort > samples.txt
    sort -t $'\t' -k1,1 "$groups" | join -t $'\t' samples.txt - > labelled.tsv

    : > keep.txt
    for pop in $(cut -f2 labelled.tsv | sort -u); do
        awk -F'\t' -v p="$pop" '$2 == p { print $1 }' labelled.tsv > members.txt
        available=$(wc -l < members.txt)
        n=${counts[$pop]:-$available}

        shuf -n "$n" --random-source=<(seeded "$seed.$pop") members.txt >> keep.txt
    done

    # restore the VCF's original sample order
    bcftools query -l "$vcf" | grep -Fxf keep.txt > keep.ordered.txt

    bcftools view -S keep.ordered.txt -Oz --write-index=csi \
        -o "$cohort.$chr.downsampled.vcf.gz" "$vcf"
done

mv -- ref."$chr".downsampled.vcf.gz ref."$chr".downsampled.vcf.gz.csi keep.ordered.txt "$out/"