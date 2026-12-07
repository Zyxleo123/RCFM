#!/bin/bash
#SBATCH --job-name=tahoe-split
#SBATCH --partition=cpu
#SBATCH --cpus-per-task=2
#SBATCH --mem=32G
#SBATCH --time=00:30:00
# Frozen split: unseen drugs (all doses) + held-out 0.5 uM for other drugs; plate-matched control counts.
set -euo pipefail
REPO_DIR="${SLURM_SUBMIT_DIR:-$PWD}"
[[ -f "$REPO_DIR/slurm/tahoe/preamble.sh" ]] || { echo "submit from the repository root (slurm/tahoe/submit.sh)" >&2; exit 1; }
source "$REPO_DIR/slurm/tahoe/preamble.sh" "$@"

python -m sciplex_tahoe.split --out "$TAHOE_OUT" --samples-csv "$TAHOE_ROOT/profile/samples.csv" \
  --split-file "$SPLIT_FILE" --summary "$TAHOE_ROOT/split/summary.json"
