#!/bin/bash
#SBATCH --job-name=tahoe-ours
#SBATCH --partition=gpu
#SBATCH --gres=gpu:1
#SBATCH --cpus-per-task=4
#SBATCH --mem=64G
#SBATCH --time=12:00:00
# One array task per arm of $ARMS: for each seed in $SEEDS, train Ours on that arm's condition response
# embedding (CellFlow environment) and generate val/test/ood cells. Tested on 11 GB RTX 2080 Ti GPUs;
# on V100 the pinned JAX could not load cuSPARSE and fell back to CPU.
set -euo pipefail
REPO_DIR="${SLURM_SUBMIT_DIR:-$PWD}"
[[ -f "$REPO_DIR/slurm/tahoe/preamble.sh" ]] || { echo "submit from the repository root (slurm/tahoe/submit.sh)" >&2; exit 1; }
JOB_VENV_VAR=CELLFLOW_VENV
source "$REPO_DIR/slurm/tahoe/preamble.sh" "$@"

ARM=$(array_item ARMS)
TAG="${ARM%%:*}"
for SEED in $SEEDS; do
  echo "== $TAG seed $SEED"
  python -m sciplex_standard.ours train --seed "$SEED" --file "$BENCH_FILE" --root "$BENCH_ROOT" \
    --molecules "$BENCH_ROOT/unimol_embed.npz" --tag "$TAG" --teacher "${TAG}.npz"
  python -m sciplex_standard.ours generate --seed "$SEED" --file "$BENCH_FILE" --root "$BENCH_ROOT" \
    --molecules "$BENCH_ROOT/unimol_embed.npz" --tag "$TAG" --teacher "${TAG}.npz"
done
