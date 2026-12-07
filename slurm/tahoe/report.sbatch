#!/bin/bash
#SBATCH --job-name=tahoe-report
#SBATCH --partition=cpu
#SBATCH --cpus-per-task=2
#SBATCH --mem=8G
#SBATCH --time=00:30:00
# Tables from the saved scores (held-out dose, unseen drugs, by response strength) -> $BENCH_ROOT/report.md.
set -euo pipefail
REPO_DIR="${SLURM_SUBMIT_DIR:-$PWD}"
[[ -f "$REPO_DIR/slurm/tahoe/preamble.sh" ]] || { echo "submit from the repository root (slurm/tahoe/submit.sh)" >&2; exit 1; }
source "$REPO_DIR/slurm/tahoe/preamble.sh" "$@"

read -ra arms <<<"$ARMS"
python -m sciplex_tahoe.report --root "$BENCH_ROOT" --ref "${REPORT_REF:-${arms[0]%%:*}}"
