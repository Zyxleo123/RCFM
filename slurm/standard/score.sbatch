#!/bin/bash
#SBATCH --job-name=std-score
#SBATCH --partition=cpu
#SBATCH --cpus-per-task=8
#SBATCH --mem=48G
#SBATCH --time=03:00:00
# One array task per split of $SPLITS: DOLORIS's metrics + MMD² for every method's saved cells and the references.
set -euo pipefail
REPO_DIR="${SLURM_SUBMIT_DIR:-$PWD}"
[[ -f "$REPO_DIR/slurm/standard/preamble.sh" ]] || { echo "submit from the repository root (slurm/standard/submit.sh)" >&2; exit 1; }
source "$REPO_DIR/slurm/standard/preamble.sh" "$@"
SPLIT=$(array_item SPLITS)
python -m sciplex_standard.evaluate score --split "$SPLIT" --file "$STD_FILE" --root "$STD_ROOT"
