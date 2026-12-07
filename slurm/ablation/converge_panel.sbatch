#!/bin/bash
#SBATCH --job-name=rep-abl-convpanel
#SBATCH --partition=gpu
#SBATCH --gres=gpu:1
#SBATCH --cpus-per-task=4
#SBATCH --mem=24G
#SBATCH --time=06:00:00
# One array task per arm of $CONVERGE_PANEL_ARMS ("name:variant[:monitor]"): the held-out-dose panel version of
# converge.sbatch (sciplex_ablation.converge_panel) -> $ABL_ROOT/converge_panel/<name>/seed_<s>/. Finished seeds are skipped.
# ~15 min per seed on an RTX 2080 Ti.
set -euo pipefail
REPO_DIR="${SLURM_SUBMIT_DIR:-$PWD}"
[[ -f "$REPO_DIR/slurm/ablation/preamble.sh" ]] || { echo "submit from the repository root (slurm/ablation/submit.sh)" >&2; exit 1; }
JOB_VENV_VAR=CELLFLOW_VENV
source "$REPO_DIR/slurm/ablation/preamble.sh" "$@"
ITEM=$(array_item CONVERGE_PANEL_ARMS)
IFS=: read -r NAME VARIANT MODE <<<"$ITEM"
extra=()
[[ "${MODE:-}" == monitor ]] && extra=(--monitor-only)
for SEED in $SEEDS; do
  echo "== converge_panel $NAME (configs/interp/cellflow_$VARIANT.json ${MODE:-}) seed $SEED"
  python -m sciplex_ablation.converge_panel --variant "$VARIANT" --name "$NAME" --seed "$SEED" \
    --root "$ABL_ROOT" --src "$INTERP_SRC" --panel "$PANEL" "${extra[@]}"
done
