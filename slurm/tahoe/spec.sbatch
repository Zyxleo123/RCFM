#!/bin/bash
#SBATCH --job-name=tahoe-spec
#SBATCH --partition=cpu
#SBATCH --cpus-per-task=8
#SBATCH --mem=96G
#SBATCH --time=02:00:00
# Evaluation spec (PCA + MMD bandwidths from control + train cells) and the drug -> SMILES table.
set -euo pipefail
REPO_DIR="${SLURM_SUBMIT_DIR:-$PWD}"
[[ -f "$REPO_DIR/slurm/tahoe/preamble.sh" ]] || { echo "submit from the repository root (slurm/tahoe/submit.sh)" >&2; exit 1; }
source "$REPO_DIR/slurm/tahoe/preamble.sh" "$@"

python -m sciplex_standard.data spec --file "$BENCH_FILE"
mkdir -p "$BENCH_ROOT"
python -m sciplex_standard.data smiles --file "$BENCH_FILE" --out "$BENCH_ROOT/smiles.csv"
