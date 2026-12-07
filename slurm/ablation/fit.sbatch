#!/bin/bash
#SBATCH --job-name=rep-abl-fit
#SBATCH --partition=gpu
#SBATCH --gres=gpu:1
#SBATCH --cpus-per-task=4
#SBATCH --mem=24G
#SBATCH --time=10:00:00
# One array task per arm of $ABL_ARMS: train configs/ablation/std_<arm>.json on the standard sci-Plex 3 benchmark for
# every seed and generate val/test/ood cells -> $ABL_ROOT/preds/abl_<arm>. Same pipeline as Ours
# (sciplex_standard.ours), same condition response embedding file; finished seeds are skipped (resumable).
# Ours takes ~15 min per seed on an RTX 2080 Ti.
set -euo pipefail
REPO_DIR="${SLURM_SUBMIT_DIR:-$PWD}"
[[ -f "$REPO_DIR/slurm/ablation/preamble.sh" ]] || { echo "submit from the repository root (slurm/ablation/submit.sh)" >&2; exit 1; }
JOB_VENV_VAR=CELLFLOW_VENV
source "$REPO_DIR/slurm/ablation/preamble.sh" "$@"
ARM=$(array_item ABL_ARMS)
CONFIG="$REPO/configs/ablation/std_$ARM.json"
[[ -f "$CONFIG" ]] || { echo "missing $CONFIG" >&2; exit 2; }
mkdir -p "$ABL_ROOT/teacher"
ln -sf "$STD_SRC/teacher/$ABL_TEACHER" "$ABL_ROOT/teacher/$ABL_TEACHER"
for SEED in $SEEDS; do
  echo "== abl_$ARM seed $SEED config $CONFIG"
  python -m sciplex_standard.ours train --seed "$SEED" --file "$STD_FILE" --root "$ABL_ROOT" \
    --molecules "$STD_SRC/unimol_embed.npz" --tag "abl_$ARM" --teacher "$ABL_TEACHER" --config "$CONFIG"
  python -m sciplex_standard.ours generate --seed "$SEED" --file "$STD_FILE" --root "$ABL_ROOT" \
    --molecules "$STD_SRC/unimol_embed.npz" --tag "abl_$ARM" --teacher "$ABL_TEACHER"
done
