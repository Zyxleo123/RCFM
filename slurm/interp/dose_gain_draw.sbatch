#!/bin/bash
#SBATCH --job-name=interp-dose-gain-draw
#SBATCH --partition=cpu
#SBATCH --cpus-per-task=2
#SBATCH --mem=4G
#SBATCH --time=00:15:00
# Dose-gain figures from the files dose_gain_collect saved; redraws without the panel or any model.
set -euo pipefail
REPO_DIR="${SLURM_SUBMIT_DIR:-$PWD}"
[[ -f "$REPO_DIR/slurm/interp/preamble.sh" ]] || { echo "submit from the repository root (slurm/interp/submit.sh)" >&2; exit 1; }
source "$REPO_DIR/slurm/interp/preamble.sh" "$@"

python -m sciplex_interp.dose_gain draw --arm "${FIG_ARM:?set FIG_ARM}" --root "$INTERP_ROOT"
