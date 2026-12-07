#!/bin/bash
#SBATCH --job-name=tahoe-doloris
#SBATCH --partition=gpu
#SBATCH --gres=gpu:1
#SBATCH --cpus-per-task=4
#SBATCH --mem=64G
#SBATCH --time=12:00:00
# One array task per group of $FIT_GROUPS: train the DOLORIS port (resumes from its last checkpoint) and
# generate val/test/ood cells. Tested on a 16 GB V100.
set -euo pipefail
REPO_DIR="${SLURM_SUBMIT_DIR:-$PWD}"
[[ -f "$REPO_DIR/slurm/tahoe/preamble.sh" ]] || { echo "submit from the repository root (slurm/tahoe/submit.sh)" >&2; exit 1; }
source "$REPO_DIR/slurm/tahoe/preamble.sh" "$@"

GROUP=$(array_item FIT_GROUPS)
IFS=, read -ra group <<<"$GROUP"
for SEED in "${group[@]}"; do
  echo "== doloris seed $SEED"
  python -m sciplex_standard.doloris train --seed "$SEED" --file "$BENCH_FILE" --root "$BENCH_ROOT" --molecules "$BENCH_ROOT/unimol_embed.npz"
  python -m sciplex_standard.doloris generate --seed "$SEED" --file "$BENCH_FILE" --root "$BENCH_ROOT" --molecules "$BENCH_ROOT/unimol_embed.npz"
done
