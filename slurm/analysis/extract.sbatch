#!/bin/bash
#SBATCH --job-name=wrfan-extract
#SBATCH --partition=cpu
#SBATCH --cpus-per-task=4
#SBATCH --mem=24G
#SBATCH --time=02:00:00
# One array task per registered chemCPA method (configs/chemcpa_*.json, sorted): compact
# extracts of every saved prediction file. Skips existing extracts on resubmit.
# CellFlow's predictions may sit on another host; make its extracts there (see extract.py).
set -euo pipefail
REPO_DIR="${SLURM_SUBMIT_DIR:-$PWD}"
[[ -f "$REPO_DIR/slurm/analysis/preamble.sh" ]] || { echo "submit from the repository root (slurm/analysis/submit.sh)" >&2; exit 1; }
source "$REPO_DIR/slurm/analysis/preamble.sh" "$@"

python -m sciplex_analysis.extract predictions --model chemcpa --task-index "${SLURM_ARRAY_TASK_ID:?array job}" \
  --data "$PANEL" --root "$ANALYSIS_ROOT"
