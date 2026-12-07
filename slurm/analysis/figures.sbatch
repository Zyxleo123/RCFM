#!/bin/bash
#SBATCH --job-name=wrfan-figures
#SBATCH --partition=cpu
#SBATCH --cpus-per-task=4
#SBATCH --mem=16G
#SBATCH --time=00:30:00
# Figures and report.md from the analysis tables and extracts only; redraws in minutes.
set -euo pipefail
REPO_DIR="${SLURM_SUBMIT_DIR:-$PWD}"
[[ -f "$REPO_DIR/slurm/analysis/preamble.sh" ]] || { echo "submit from the repository root (slurm/analysis/submit.sh)" >&2; exit 1; }
source "$REPO_DIR/slurm/analysis/preamble.sh" "$@"

python -m sciplex_analysis.figures --root "$ANALYSIS_ROOT"
