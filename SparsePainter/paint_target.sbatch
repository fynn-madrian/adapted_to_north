#!/bin/bash
#SBATCH -A uppmax2026-1-301
#SBATCH -p pelle
#SBATCH -J paint_target
#SBATCH --array=1-22
#SBATCH -c 4
#SBATCH --mem=16G
#SBATCH -t 03:00:00
#SBATCH --output=/gorilla/proj/northadapt/private/$USER/sparsepainter/sparsepainter-%j/sparsepainter-%A_%a.log

set -eo pipefail
run=${1:?Pass the QC run directory}
painter=${2:-/gorilla/proj/northadapt/softwares/SparsePainter/SparsePainter}
source "$SLURM_SUBMIT_DIR/SparsePainter/common.sh" target-vs-reference

bcftools view -r "$region" -Oz -o target.vcf.gz "$target"
bcftools query -l target.vcf.gz > target.names
#note

module purge
module load Armadillo/14.0.3-foss-2024a
"$painter" -reffile ref.vcf.gz -targetfile target.vcf.gz -popfile ref.pop \
    -namefile target.names -mapfile map.txt -out "chr$chr" -ncores "$SLURM_CPUS_PER_TASK" \
    -aveind -aveSNP -AAS -LDAS -prob
