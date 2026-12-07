#!/bin/bash
#SBATCH --job-name=wrfan-analyze
#SBATCH --partition=cpu
#SBATCH --cpus-per-task=8
#SBATCH --mem=32G
#SBATCH --time=01:00:00
# Tables for the six analyses from extracts plus CellFlow's committed CSVs (no models).
set -euo pipefail
REPO_DIR="${SLURM_SUBMIT_DIR:-$PWD}"
[[ -f "$REPO_DIR/slurm/analysis/preamble.sh" ]] || { echo "submit from the repository root (slurm/analysis/submit.sh)" >&2; exit 1; }
source "$REPO_DIR/slurm/analysis/preamble.sh" "$@"

python -m sciplex_analysis.analyze --root "$ANALYSIS_ROOT" --n-boot "$N_BOOT"
