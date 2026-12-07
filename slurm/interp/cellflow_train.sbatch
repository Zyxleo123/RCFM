#!/bin/bash
#SBATCH --job-name=interp-cellflow-train
#SBATCH --partition=gpu
#SBATCH --gres=gpu:1
#SBATCH --cpus-per-task=4
#SBATCH --mem=24G
#SBATCH --time=03:00:00
# One array task per (variant, seed) of $VARIANTS x $SEEDS: train CellFlow from
# configs/interp/cellflow_<variant>.json into $INTERP_ROOT/cellflow/<variant> (min validation MMD²
# checkpoint). Skips a finished seed. The model has
# about 6M parameters.
set -euo pipefail
REPO_DIR="${SLURM_SUBMIT_DIR:-$PWD}"
[[ -f "$REPO_DIR/slurm/interp/preamble.sh" ]] || { echo "submit from the repository root (slurm/interp/submit.sh)" >&2; exit 1; }
JOB_VENV_VAR=CELLFLOW_VENV
source "$REPO_DIR/slurm/interp/preamble.sh" "$@"
array_task

extra=()
[[ -n "$CELLFLOW_CONFIG" ]] && extra=(--config "$CELLFLOW_CONFIG")
python -m sciplex_interp.cellflow train --variant "$VARIANT" --seed "$SEED" --data "$PANEL" --root "$INTERP_ROOT" "${extra[@]}"
