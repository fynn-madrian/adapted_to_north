#!/bin/bash
# Merge per-chromosome VCFs into one file per panel:
#   target    <- 06_restore_phased/output/chrN/target.N.phased.vcf.gz
#   reference <- 07_downsample/output/chrN/ref.N.downsampled.vcf.gz
#
# Usage: bash merge_chromosomes.sh [qc_dir] [out_dir] [threads]

set -euo pipefail

QC_DIR=${1:-/gorilla/proj/northadapt/private/fynn/qc_masked_LoNUii}
OUT_DIR=${2:-$QC_DIR/08_merged}
THREADS=${3:-4}

mkdir -p "$OUT_DIR"

TARGET_LIST="$OUT_DIR/target.files.txt"
REF_LIST="$OUT_DIR/ref.files.txt"
: > "$TARGET_LIST"
: > "$REF_LIST"

# Build file lists in chromosome order, failing early if anything is missing
for chr in $(seq 1 22); do
    target="$QC_DIR/06_restore_phased/output/chr$chr/target.$chr.phased.vcf.gz"
    ref="$QC_DIR/07_reference_downsample/output/chr$chr/ref.$chr.downsampled.vcf.gz"

    for f in "$target" "$ref"; do
        if [[ ! -s "$f" ]]; then
            echo "Missing: $f" >&2
            exit 1
        fi
    done

    echo "$target" >> "$TARGET_LIST"
    echo "$ref" >> "$REF_LIST"
done

merge() {
    local list=$1
    local out=$2
    echo "Merging $(wc -l < "$list") files -> $out"
    bcftools concat --file-list "$list" --threads "$THREADS" -Oz -o "$out"
    bcftools index --csi --threads "$THREADS" "$out"
}

merge "$TARGET_LIST" "$OUT_DIR/target.phased.vcf.gz"
merge "$REF_LIST"    "$OUT_DIR/ref.downsampled.vcf.gz"

echo "Done. Outputs in $OUT_DIR"
