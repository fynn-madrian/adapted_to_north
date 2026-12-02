# SparsePainter

## Run on Pelle

From the repository root on Pelle, set `run` to the completed QC run directory.
The scripts default to the shared binary with the chromosome 1 LDAS fix at
`/gorilla/proj/northadapt/softwares/SparsePainter/SparsePainter`. Start with a
single-chromosome test.

```bash
sbatch --array=1 SparsePainter/paint_target.sbatch "$run"
```

Run either mode independently after QC step 06. Both use four threads per chromosome on autosomes 1–22.

```bash
sbatch SparsePainter/paint_target.sbatch "$run"
sbatch SparsePainter/paint_reference.sbatch "$run"
```

To select a different binary, pass its absolute path as the second argument.

## Inputs and outputs

Both jobs read the phased VCFs from `$run/06_restore_phased/output/chrN/`. The
example run exported **741,533 transversions** for **156 targets and 182
reference donors** before LD pruning. The shared GRCh37 map covers **741,527**
of those SNPs.

The map on Pelle is `/gorilla/proj/northadapt/data/map/plink.GRCh37.map.zip`.
It is the HapMap Phase II recombination map lifted from build 35 to GRCh37
and formatted for PLINK by Brian Browning. [Beagle genetic map downloads](https://bochet.gcc.biostat.washington.edu/beagle/genetic_maps/)

For each chromosome, [common.sh](common.sh) interpolates genetic positions in
centimorgans and keeps SNPs within the map's span. It labels donors in VCF
sample order from `/gorilla/proj/northadapt/data/reference/reference_groups.tsv`,
with the [repository manifest](../inputs/reference/reference_groups.tsv) as a
fallback.

| Script | Parameters | What it writes |
| --- | --- | --- |
| [Target vs. reference](paint_target.sbatch) | `-aveind -aveSNP -AAS -LDAS -prob` | Local ancestry probabilities, average copying per SNP and individual, AAS, and LDAS. |
| [Reference vs. reference](paint_reference.sbatch) | `-loo -aveind -chunkcount -chunklength` | Average copying per individual, chunk counts, and chunk lengths from leave-one-out painting. |

Results go to `/gorilla/proj/northadapt/private/$USER/sparsepainter-<job>/<mode>/chr<chromosome>/`.
Slurm logs go to `sparsepainter-<job>_<chromosome>.log` in the same private project directory.
