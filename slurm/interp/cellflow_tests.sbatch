#!/bin/bash
#SBATCH --job-name=interp-cellflow-tests
#SBATCH --partition=cpu
#SBATCH --cpus-per-task=4
#SBATCH --mem=8G
#SBATCH --time=00:30:00
# Unit tests of the CellFlow study code, on a tiny synthetic panel with CPU JAX.
set -euo pipefail
REPO_DIR="${SLURM_SUBMIT_DIR:-$PWD}"
[[ -f "$REPO_DIR/slurm/interp/preamble.sh" ]] || { echo "submit from the repository root (slurm/interp/submit.sh)" >&2; exit 1; }
JOB_VENV_VAR=CELLFLOW_VENV
source "$REPO_DIR/slurm/interp/preamble.sh" "$@"

JAX_PLATFORMS=cpu python -m pytest tests/test_cellflow.py -q -x
