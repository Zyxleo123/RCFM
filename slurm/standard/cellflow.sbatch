#!/bin/bash
#SBATCH --job-name=std-cellflow
#SBATCH --partition=gpu
#SBATCH --gres=gpu:1
#SBATCH --cpus-per-task=4
#SBATCH --mem=24G
#SBATCH --time=04:00:00
# One array task per seed group of $FIT_GROUPS (as the submitter sets it): train plain CellFlow (sciplex_standard.ours with configs/standard_cellflow_v1.json:
# no condition response embedding, no grouped velocity matching) and generate val/test/ood cells -> preds/cellflow.
# Tested on 11 GB RTX 2080 Ti GPUs; the pinned CellFlow (JAX) environment failed to load cuSPARSE on V100.
# Ours on this benchmark takes ~25-30 min per seed with the same pipeline.
set -euo pipefail
REPO_DIR="${SLURM_SUBMIT_DIR:-$PWD}"
[[ -f "$REPO_DIR/slurm/standard/preamble.sh" ]] || { echo "submit from the repository root (slurm/standard/submit.sh)" >&2; exit 1; }
JOB_VENV_VAR=CELLFLOW_VENV
source "$REPO_DIR/slurm/standard/preamble.sh" "$@"
GROUP=$(array_item FIT_GROUPS)
IFS=, read -ra group <<<"$GROUP"
for SEED in "${group[@]}"; do
  echo "== cellflow seed $SEED"
  python -m sciplex_standard.ours train --seed "$SEED" --file "$STD_FILE" --root "$STD_ROOT" \
    --molecules "$STD_ROOT/unimol_embed.npz" --tag cellflow --config "$REPO/configs/standard_cellflow_v1.json"
  python -m sciplex_standard.ours generate --seed "$SEED" --file "$STD_FILE" --root "$STD_ROOT" \
    --molecules "$STD_ROOT/unimol_embed.npz" --tag cellflow
done
