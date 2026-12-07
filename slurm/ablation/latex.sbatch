#!/bin/bash
#SBATCH --job-name=rep-abl-latex
#SBATCH --partition=cpu
#SBATCH --cpus-per-task=1
#SBATCH --mem=4G
#SBATCH --time=00:10:00
# LaTeX tables of the ablation results for the paper (sciplex_ablation.latex) from the saved CSV/JSON tables;
# run by collect too; this stage only redraws the tables (no scoring, no bootstrap).
set -euo pipefail
REPO_DIR="${SLURM_SUBMIT_DIR:-$PWD}"
[[ -f "$REPO_DIR/slurm/ablation/preamble.sh" ]] || { echo "submit from the repository root (slurm/ablation/submit.sh)" >&2; exit 1; }
source "$REPO_DIR/slurm/ablation/preamble.sh" "$@"
python -m sciplex_ablation.latex --root "$ABL_ROOT" --out "$ABL_ROOT/tex"
