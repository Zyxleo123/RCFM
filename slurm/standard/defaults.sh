# Configuration for the standard sci-Plex3 benchmark (chemCPA data, DOLORIS protocol); sourced by
# submit.sh and preamble.sh. Arguments: an env-file path is sourced, VAR=value is exported.

for arg in "$@"; do
  if [[ "$arg" == *=* ]]; then
    export "$arg"
  elif [[ -f "$arg" ]]; then
    set -a
    source "$arg"
    set +a
  else
    echo "defaults.sh: argument is neither VAR=value nor a file: $arg" >&2
    return 2
  fi
done

export REPO="${REPO:-$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)}"
export VENV="${VENV:-$REPO/.venv}"
export CELLFLOW_VENV="${CELLFLOW_VENV:-$REPO/envs/cellflow}"
export UNIMOL_VENV="${UNIMOL_VENV:-$REPO/envs/unimol}"
export UNIMOL_WEIGHTS="${UNIMOL_WEIGHTS:-$REPO/envs/unimol_weights}"
# chemCPA's processed sci-Plex3 (sha256 57800e7c...), downloaded from the chemCPA-datasets bucket.
export STD_FILE="${STD_FILE:-$REPO/data/sciplex3/chemcpa/sciplex_complete_middle_subset.h5ad}"
export STD_ROOT="${STD_ROOT:-$REPO/results/standard}"
export SEEDS="${SEEDS:-0 1 2}"
# Seeds run in one GPU job, comma-separated, groups separated by spaces (one seed per GPU job by default).
export FIT_GROUPS="${FIT_GROUPS:-$SEEDS}"
export SPLITS="${SPLITS:-test ood val}"
export STAGES="${STAGES:-prep embed teacher ours doloris score slices report}"
export AFTER="${AFTER:-}"
# Added report sections (sciplex_standard.slices): splits to extract, reference arm, arms shown.
export SLICE_SPLITS="${SLICE_SPLITS:-test ood}"
export SLICE_REF="${SLICE_REF:-ours_v2_cal_cv}"
export SLICE_METHODS="${SLICE_METHODS:-doloris_bestval ours_v2s ours_v2s_cal_cv ours_v2_cal_cv}"
