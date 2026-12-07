#!/bin/bash
#SBATCH --job-name=interp-teacher-viz-draw
#SBATCH --partition=cpu
#SBATCH --cpus-per-task=2
#SBATCH --mem=4G
#SBATCH --time=00:15:00
# Teacher-vector figures from the files teacher_viz_collect saved; redraws without the panel or any model.
set -euo pipefail
REPO_DIR="${SLURM_SUBMIT_DIR:-$PWD}"
[[ -f "$REPO_DIR/slurm/interp/preamble.sh" ]] || { echo "submit from the repository root (slurm/interp/submit.sh)" >&2; exit 1; }
source "$REPO_DIR/slurm/interp/preamble.sh" "$@"

python -m sciplex_interp.teacher_viz draw --root "$INTERP_ROOT"
