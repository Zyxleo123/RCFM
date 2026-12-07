#!/bin/bash
#SBATCH --job-name=interp-teacher-viz-tests
#SBATCH --partition=cpu
#SBATCH --cpus-per-task=2
#SBATCH --mem=8G
#SBATCH --time=00:15:00
# The statistics behind the teacher's coordinate figures, on synthetic data with known answers.
set -euo pipefail
REPO_DIR="${SLURM_SUBMIT_DIR:-$PWD}"
[[ -f "$REPO_DIR/slurm/interp/preamble.sh" ]] || { echo "submit from the repository root (slurm/interp/submit.sh)" >&2; exit 1; }
source "$REPO_DIR/slurm/interp/preamble.sh" "$@"

python -m pytest -q tests/test_teacher_viz.py
