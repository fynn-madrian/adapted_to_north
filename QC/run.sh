#!/bin/bash
set -euo pipefail

cd -- "$(dirname -- "$0")"
private="/gorilla/proj/northadapt/private/$USER"
run=$(mktemp -d "$private/qc_masked_XXXXXX")
echo "QC outputs: $run"

previous=
for stage in 01_* 02_* 03_* 04_* 05_* 06_* 07_*; do
    logs="$run/$stage/output/logs"
    mkdir -p "$logs"
    options=(--parsable --job-name="$stage" --output="$logs/%A_%a.log")
    if [[ -n $previous ]]; then
        options+=(--dependency="afterok:$previous")
    fi

    job=$(sbatch "${options[@]}" "$stage/"*.sbatch "$run" "$PWD/..")
    previous=${job%%;*}
    echo "$stage: $previous"
done
