#!/bin/bash
#SBATCH --job-name=tahoe-chemcpa
#SBATCH --partition=gpu
#SBATCH --gres=gpu:1
#SBATCH --cpus-per-task=4
#SBATCH --mem=64G
#SBATCH --time=12:00:00
# One array task per seed of $SEEDS: train chemCPA (sciplex_standard.chemcpa, Gaussian decoder, Uni-Mol drug input)
# and generate val/test/ood cells -> preds/chemcpa.
set -euo pipefail
REPO_DIR="${SLURM_SUBMIT_DIR:-$PWD}"
[[ -f "$REPO_DIR/slurm/tahoe/preamble.sh" ]] || { echo "submit from the repository root (slurm/tahoe/submit.sh)" >&2; exit 1; }
source "$REPO_DIR/slurm/tahoe/preamble.sh" "$@"

SEED=$(array_item SEEDS)
echo "== chemcpa seed $SEED"
python -m sciplex_standard.chemcpa train --seed "$SEED" --file "$BENCH_FILE" --root "$BENCH_ROOT" --molecules "$BENCH_ROOT/unimol_embed.npz"
python -m sciplex_standard.chemcpa generate --seed "$SEED" --file "$BENCH_FILE" --root "$BENCH_ROOT" --molecules "$BENCH_ROOT/unimol_embed.npz"
