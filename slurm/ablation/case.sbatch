#!/bin/bash
#SBATCH --job-name=rep-abl-case
#SBATCH --partition=cpu
#SBATCH --cpus-per-task=2
#SBATCH --mem=24G
#SBATCH --time=00:20:00
# Case study of predicted mean shifts for the unseen drugs (sciplex_ablation.case_unseen): embedding reconstruction
# V^T z_c and the mean of seen drugs against the measured shift, from cached arrays. No model, no generated cells.
set -euo pipefail
REPO_DIR="${SLURM_SUBMIT_DIR:-$PWD}"
[[ -f "$REPO_DIR/slurm/ablation/preamble.sh" ]] || { echo "submit from the repository root (slurm/ablation/submit.sh)" >&2; exit 1; }
source "$REPO_DIR/slurm/ablation/preamble.sh" "$@"
python -m sciplex_ablation.case_unseen --root "$STD_SRC" --out "$ABL_ROOT" --panel "$PANEL"
