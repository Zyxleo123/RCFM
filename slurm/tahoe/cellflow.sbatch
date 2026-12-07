#!/bin/bash
#SBATCH --job-name=tahoe-cellflow
#SBATCH --partition=gpu
#SBATCH --gres=gpu:1
#SBATCH --cpus-per-task=4
#SBATCH --mem=64G
#SBATCH --time=12:00:00
# One array task per seed of $SEEDS: train plain CellFlow (sciplex_standard.ours with configs/standard_cellflow_v1.json:
# no condition response embedding, no grouped velocity matching) and generate val/test/ood cells -> preds/cellflow.
# Tested on 11 GB RTX 2080 Ti GPUs (on V100 the pinned JAX could not load cuSPARSE).
set -euo pipefail
REPO_DIR="${SLURM_SUBMIT_DIR:-$PWD}"
[[ -f "$REPO_DIR/slurm/tahoe/preamble.sh" ]] || { echo "submit from the repository root (slurm/tahoe/submit.sh)" >&2; exit 1; }
JOB_VENV_VAR=CELLFLOW_VENV
source "$REPO_DIR/slurm/tahoe/preamble.sh" "$@"

SEED=$(array_item SEEDS)
echo "== cellflow seed $SEED"
python -m sciplex_standard.ours train --seed "$SEED" --file "$BENCH_FILE" --root "$BENCH_ROOT" \
  --molecules "$BENCH_ROOT/unimol_embed.npz" --tag cellflow --config "$REPO/configs/standard_cellflow_v1.json"
python -m sciplex_standard.ours generate --seed "$SEED" --file "$BENCH_FILE" --root "$BENCH_ROOT" \
  --molecules "$BENCH_ROOT/unimol_embed.npz" --tag cellflow
