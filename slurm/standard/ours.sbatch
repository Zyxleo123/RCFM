#!/bin/bash
#SBATCH --job-name=std-ours
#SBATCH --partition=gpu
#SBATCH --gres=gpu:1
#SBATCH --cpus-per-task=4
#SBATCH --mem=24G
#SBATCH --time=02:00:00
# One array task per group of $FIT_GROUPS: for each seed, train Ours (CellFlow environment; a partial
# run restarts) and generate val/test/ood cells under both checkpoint rules (skips finished files).
# Tested on 11 GB RTX 2080 Ti GPUs; a seed takes ~25-30 min.
set -euo pipefail
REPO_DIR="${SLURM_SUBMIT_DIR:-$PWD}"
[[ -f "$REPO_DIR/slurm/standard/preamble.sh" ]] || { echo "submit from the repository root (slurm/standard/submit.sh)" >&2; exit 1; }
JOB_VENV_VAR=CELLFLOW_VENV
source "$REPO_DIR/slurm/standard/preamble.sh" "$@"
GROUP=$(array_item FIT_GROUPS)
IFS=, read -ra group <<<"$GROUP"
for SEED in "${group[@]}"; do
  echo "== ours seed $SEED"
  python -m sciplex_standard.ours train --seed "$SEED" --file "$STD_FILE" --root "$STD_ROOT"
  python -m sciplex_standard.ours generate --seed "$SEED" --file "$STD_FILE" --root "$STD_ROOT"
done
