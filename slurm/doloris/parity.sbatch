#!/bin/bash
#SBATCH --job-name=doloris-parity
#SBATCH --partition=gpu
#SBATCH --gres=gpu:1
#SBATCH --cpus-per-task=4
#SBATCH --mem=16G
#SBATCH --time=00:20:00
# Parity of the port with the released DOLORIS code (tests/parity_doloris.py). Needs a GPU because
# the released model hard-codes 'cuda'.
# Exits 1 if any check fails; nothing depends on it.
set -euo pipefail
REPO_DIR="${SLURM_SUBMIT_DIR:-$PWD}"
[[ -f "$REPO_DIR/slurm/doloris/preamble.sh" ]] || { echo "submit from the repository root (slurm/doloris/submit.sh)" >&2; exit 1; }
source "$REPO_DIR/slurm/doloris/preamble.sh" "$@"

python tests/parity_doloris.py --doloris-src "$DOLORIS_SRC" --pyg-site "$PYG_SITE" --out "$DOLORIS_ROOT/parity.json"
