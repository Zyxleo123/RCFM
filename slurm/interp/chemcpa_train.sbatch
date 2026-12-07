#!/bin/bash
#SBATCH --job-name=interp-chemcpa-train
#SBATCH --partition=gpu
#SBATCH --gres=gpu:1
#SBATCH --cpus-per-task=4
#SBATCH --mem=16G
#SBATCH --time=01:00:00
# One array task per (variant, seed) of $VARIANTS x $SEEDS: train chemCPA from
# configs/interp/chemcpa_<variant>.json into $CHEMCPA_ROOT/<variant> (min validation MMD²
# checkpoint, as for the baselines). Skips a finished seed. chemCPA needs
# < 2 GB of GPU memory.
set -euo pipefail
REPO_DIR="${SLURM_SUBMIT_DIR:-$PWD}"
[[ -f "$REPO_DIR/slurm/interp/preamble.sh" ]] || { echo "submit from the repository root (slurm/interp/submit.sh)" >&2; exit 1; }
source "$REPO_DIR/slurm/interp/preamble.sh" "$@"
array_task

config="configs/interp/chemcpa_$VARIANT.json"
[[ -f "$config" ]] || { echo "missing $config" >&2; exit 1; }
python -m sciplex_baselines.chemcpa train --data "$PANEL" --chemicals "$CHEMICALS" \
  --config "$config" --out "$CHEMCPA_ROOT/$VARIANT" --seeds "$SEED" --device cuda --threads "$THREADS"
