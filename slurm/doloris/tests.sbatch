#!/bin/bash
#SBATCH --job-name=doloris-tests
#SBATCH --partition=cpu
#SBATCH --cpus-per-task=4
#SBATCH --mem=8G
#SBATCH --time=00:20:00
# Unit tests of the DOLORIS port and the shared metrics (CPU).
set -euo pipefail
REPO_DIR="${SLURM_SUBMIT_DIR:-$PWD}"
[[ -f "$REPO_DIR/slurm/doloris/preamble.sh" ]] || { echo "submit from the repository root (slurm/doloris/submit.sh)" >&2; exit 1; }
source "$REPO_DIR/slurm/doloris/preamble.sh" "$@"

python -m pytest -q tests/test_doloris.py tests/test_metrics.py
