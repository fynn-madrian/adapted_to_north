#run = /proj/northadapt/data
mode=$1
chr=${SLURM_ARRAY_TASK_ID:?Submit as a Slurm array}
scripts="$SLURM_SUBMIT_DIR/SparsePainter"
#phased="$run/06_restore_phased/output/chr$chr" 
#ref="$phased/ref.$chr.phased.vcf.gz"
ref="$run/reference/filtered_261207/chr$chr/ref.downsampled.$chr.vcf.gz"
target="$run/target/filtered_261207/chr$chr/target.phased.$chr.vcf.gz"
out="/gorilla/proj/northadapt/private/$USER/sparsepainter/sparsepainter-$SLURM_ARRAY_JOB_ID/$mode/chr$chr"
mkdir -p "$out"
cd "$out"

module load BCFtools/1.23.1-GCC-15.2.0

# Write map.txt and keep the VCF sites covered by the map.
map=/gorilla/proj/northadapt/data/map/plink.GRCh37.map.zip
region=$(bcftools query -f '%POS\n' "$ref" |
    /usr/bin/Rscript "$scripts/interpolate_map.R" "$map" "$chr")
bcftools view -r "$region" -Oz -o ref.vcf.gz "$ref"

# Look up donor groups in VCF sample order.
reference_groups="$SLURM_SUBMIT_DIR/inputs/reference/reference_groups.tsv"
[[ -f $reference_groups ]] || reference_groups=/gorilla/proj/northadapt/data/reference/reference_groups.tsv
bcftools query -l ref.vcf.gz > ref.names
awk 'NR == FNR { group[$1] = $2; next }
    !($1 in group) { print "Missing donor group: " $1 > "/dev/stderr"; exit 1 }
    { print $1, group[$1] }' "$reference_groups" ref.names > ref.pop
