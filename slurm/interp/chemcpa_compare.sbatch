#!/bin/bash
#SBATCH --job-name=interp-chemcpa-compare
#SBATCH --partition=cpu
#SBATCH --cpus-per-task=2
#SBATCH --mem=8G
#SBATCH --time=00:30:00
# Paired comparison of the chosen chemCPA variants ($VARIANTS) with original chemCPA, CellFlow and
# the reference rows, from frozen per-condition rows only (sciplex_interp.chemcpa_compare).
set -euo pipefail
REPO_DIR="${SLURM_SUBMIT_DIR:-$PWD}"
[[ -f "$REPO_DIR/slurm/interp/preamble.sh" ]] || { echo "submit from the repository root (slurm/interp/submit.sh)" >&2; exit 1; }
source "$REPO_DIR/slurm/interp/preamble.sh" "$@"

read -ra variants <<<"$VARIANTS"
read -ra primary <<<"$COMPARE_PRIMARY"
python -m sciplex_interp.chemcpa_compare --variants "${variants[@]}" --primary "${primary[@]}" \
  --out "$REPO/results/summary/interp"
