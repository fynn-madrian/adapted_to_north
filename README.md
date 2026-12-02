# Adapted to the North

The repo is organized by analysis. Each numbered step keeps its job script and
short README together. The QC guides include the command and filter settings
for every step. [All QC steps](QC/README.md)

```text
adapted_to_north/
├── README.md
├── QC/
│   ├── README.md
│   ├── run.sh
│   ├── 00_relatedness/
│   ├── 01_pick_cohort/
│   ├── 02_snp_filter/
│   ├── 03_mask_gp/
│   ├── 04_shared_maf/
│   ├── 05_transversions/
│   └── 06_restore_phased/
├── PCA_ADMIXTURE/
│   ├── README.md
│   ├── 01_pca/
│   └── 02_admixture/
├── SparsePainter/
│   ├── README.md
│   ├── paint_target.sbatch
│   ├── paint_reference.sbatch
│   ├── common.sh
│   └── interpolate_map.R
└── inputs/
    ├── reference/reference_groups.tsv
    └── target/metadata_exclusions.txt
```

## Analysis workflow

Start with `bash QC/run.sh` from the repository root on Pelle. It prints the
private run directory used by the downstream analyses.

| Folder | When to use it |
| --- | --- |
| [QC](QC/README.md) | Select samples and filter variants. Step 05 provides masked genotypes and step 06 restores phased calls. |
| [PCA_ADMIXTURE](PCA_ADMIXTURE/README.md) | After step 05, run PCA. ADMIXTURE uses the same LD-pruned panel produced by the PCA job. |
| [SparsePainter](SparsePainter/README.md) | After step 06, run target vs. reference and reference vs. reference on the phased panel. |

Each folder's README gives its commands and output locations. Shared data live
under `/gorilla/proj/northadapt/data/` on Pelle. Jobs write to the user's
directory under `/gorilla/proj/northadapt/private/`.

## Cohort files

QC and SparsePainter use the same reference IDs and donor groups. The scripts
look for the following files under the shared data directory first.

| Shared path | Repository fallback |
| --- | --- |
| `reference/reference_groups.tsv` | [Reference IDs and donor groups](inputs/reference/reference_groups.tsv) |
| `target/metadata_exclusions.txt` | [Target metadata exclusions](inputs/target/metadata_exclusions.txt) |
| `target/relatedness_exclusions.txt` | [Reviewed KING exclusions](QC/00_relatedness/output/exclude_target_ids.txt) |

PCA and ADMIXTURE read target labels from the shared `target/target_cohorts.tsv`.
