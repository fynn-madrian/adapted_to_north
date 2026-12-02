#!/bin/bash
#SBATCH -A uppmax2026-1-301
#SBATCH -p pelle
#SBATCH -c 4
#SBATCH --mem=5G
#SBATCH -t 00:10:00
#SBATCH --output=/gorilla/proj/northadapt/private/%u/relatedness-%j.log

set -eo pipefail
module load PLINK/2.0.0-a.6.20-gfbf-2024a

run=${1:?Pass the QC run directory}
markers=/gorilla/proj/northadapt/data/target/filtered_261123/02_related_filter/king_markers/markers.vcf.gz
out="$run/00_relatedness/output"
mkdir -p "$out"
plink2 --vcf "$markers" --double-id --make-king-table \
    --threads "$SLURM_CPUS_PER_TASK" --out "$out/king"
