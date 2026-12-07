#!/bin/bash
#SBATCH --job-name=std-report
#SBATCH --partition=cpu
#SBATCH --cpus-per-task=2
#SBATCH --mem=8G
#SBATCH --time=00:20:00
# Tables in DOLORIS's format from saved score rows only; run alone to redraw.
set -euo pipefail
REPO_DIR="${SLURM_SUBMIT_DIR:-$PWD}"
[[ -f "$REPO_DIR/slurm/standard/preamble.sh" ]] || { echo "submit from the repository root (slurm/standard/submit.sh)" >&2; exit 1; }
source "$REPO_DIR/slurm/standard/preamble.sh" "$@"
read -ra methods <<<"$SLICE_METHODS"
python -m sciplex_standard.evaluate report --root "$STD_ROOT" --ref "$SLICE_REF" --methods "${methods[@]}"
