#!/bin/bash
#SBATCH --job-name=tahoe-build
#SBATCH --partition=cpu
#SBATCH --cpus-per-task=4
#SBATCH --mem=192G
#SBATCH --time=06:00:00
# Assemble TAHOE_OUT/tahoe_subset.h5ad (log1p CP10K on HVGs + raw counts layer).
set -euo pipefail
REPO_DIR="${SLURM_SUBMIT_DIR:-$PWD}"
[[ -f "$REPO_DIR/slurm/tahoe/preamble.sh" ]] || { echo "submit from the repository root (slurm/tahoe/submit.sh)" >&2; exit 1; }
source "$REPO_DIR/slurm/tahoe/preamble.sh" "$@"

python -m sciplex_tahoe.extract build --root "$TAHOE_DATA" --out "$TAHOE_OUT" --split-file "$SPLIT_FILE"
