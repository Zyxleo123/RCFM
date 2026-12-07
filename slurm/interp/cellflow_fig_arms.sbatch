#!/bin/bash
#SBATCH --job-name=interp-cellflow-fig-arms
#SBATCH --partition=cpu
#SBATCH --cpus-per-task=2
#SBATCH --mem=8G
#SBATCH --time=00:15:00
# Every finished CellFlow arm from saved history.jsonl only: the ranking behind "best arm" and the
# training curves (sciplex_interp.cellflow_figures arms).
set -euo pipefail
REPO_DIR="${SLURM_SUBMIT_DIR:-$PWD}"
[[ -f "$REPO_DIR/slurm/interp/preamble.sh" ]] || { echo "submit from the repository root (slurm/interp/submit.sh)" >&2; exit 1; }
source "$REPO_DIR/slurm/interp/preamble.sh" "$@"

python -m sciplex_interp.cellflow_figures arms --root "$INTERP_ROOT"
