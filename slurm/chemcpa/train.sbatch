#!/bin/bash
#SBATCH --job-name=chemcpa-train
#SBATCH --partition=gpu
#SBATCH --gres=gpu:1
#SBATCH --cpus-per-task=4
#SBATCH --mem=16G
#SBATCH --time=01:00:00
# One array task per (variant, seed): train chemCPA on train + control cells and keep
# the checkpoint with the lowest validation MMD². Skips a finished seed on resubmit.
set -euo pipefail
REPO_DIR="${SLURM_SUBMIT_DIR:-$PWD}"
[[ -f "$REPO_DIR/slurm/chemcpa/preamble.sh" ]] || { echo "submit from the repository root (slurm/chemcpa/submit.sh)" >&2; exit 1; }
source "$REPO_DIR/slurm/chemcpa/preamble.sh" "$@"
array_task

python -m sciplex_baselines.chemcpa train --data "$PANEL" --chemicals "$CHEMICALS" \
  --config "configs/chemcpa_$VARIANT.json" --out "$RUN_ROOT/$VARIANT" \
  --seeds "$SEED" --device cuda --threads "$THREADS"
