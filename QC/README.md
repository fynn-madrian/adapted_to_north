# QC pipeline

Each step links to its command, parameters and outputs.

| Step | What it does |
| --- | --- |
| [00 Relatedness](00_relatedness/README.md) | KING review and target exclusions. |
| [01 Pick cohorts](01_pick_cohort/README.md) | Apply target exclusions and the reference keep list. |
| [02 Filter SNPs](02_snp_filter/README.md) | Keep biallelic SNPs and apply the INFO and reference filters. |
| [03 Mask GP](03_mask_gp/README.md) | Mask GP below 0.95 and keep SNPs with at least 90% call rate in each cohort. |
| [04 Filter shared SNPs and MAF](04_shared_maf/README.md) | Match SNPs across cohorts and keep joint MAF ≥ 1% using masked calls. |
| [05 Keep transversions](05_transversions/README.md) | Write the masked panels for PCA and ADMIXTURE. |
| [06 Restore phased calls](06_restore_phased/README.md) | Retrieve the original phased calls at the retained SNPs for SparsePainter. |

Run `bash QC/run.sh` from the repo root on Pelle to submit steps 01–07 in
order. The script prints the private run directory, referred to below as
`$run`. Each step writes its files and Slurm logs to its own `output/` folder.

### Rerun one step

From the repository root, set `run` to the existing private QC run directory.
For example, to rerun GP masking for chromosome 7 using that run's step 02 outputs:

```bash
sbatch --array=7 --output="$run/03_mask_gp/output/logs/%A_%a.log" \
    QC/03_mask_gp/mask_gp.sbatch "$run"
```

Omit `--array=7` to rerun that step for all 22 autosomes. For step 01, also
pass `"$PWD"` after `"$run"` so it can find the repository's cohort files.
A direct submission replaces the selected step's outputs for those chromosomes.
Submit dependent steps separately if they need to use the new results.




