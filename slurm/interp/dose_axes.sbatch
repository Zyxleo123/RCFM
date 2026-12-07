#!/bin/bash
#SBATCH --job-name=interp-dose-axes
#SBATCH --partition=cpu
#SBATCH --cpus-per-task=4
#SBATCH --mem=24G
#SBATCH --time=00:20:00
# Which low-dimensional axes of the ~2,000 genes carry dose? Control and training cells only.
set -euo pipefail
REPO_DIR="${SLURM_SUBMIT_DIR:-$PWD}"
[[ -f "$REPO_DIR/slurm/interp/preamble.sh" ]] || { echo "submit from the repository root (slurm/interp/submit.sh)" >&2; exit 1; }
source "$REPO_DIR/slurm/interp/preamble.sh" "$@"

python -m sciplex_interp.dose_sweep axes --data "$PANEL" --root "$INTERP_ROOT"
