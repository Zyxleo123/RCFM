# Response-Conditioned Flow Matching for Single-Cell Perturbation Prediction

Code for the paper. The method adds two components to a conditional flow-matching generator of
single-cell expression:

- **Condition response embedding**: a low-dimensional prediction of a condition's mean expression shift.
  It is fitted on training-condition averages and given to the velocity field as an extra input. For a
  seen drug it comes from a learned drug code and the dose. For an unseen drug it is a similarity-weighted
  average of the embeddings of seen drugs at the same dose.
- **Grouped velocity matching**: a loss on the flow-matching residual averaged over the cells of one
  condition. It needs no simulation of the flow.

Evaluation covers held-out doses (sci-Plex 3 HDAC-inhibitor panel), unseen drugs (sci-Plex 3 standard
split), and Tahoe-100M. Baselines are CellFlow, chemCPA, DOLORIS and non-learned references (the
adjacent-dose mixture, vehicle cells and replicate wells).

In the code, the condition response embedding is called `teacher` and grouped velocity matching is
called `mean_velocity` (config key) or `mv` (arm names).

## Repository layout

| path | contents |
|---|---|
| `sciplex_eval/` | frozen evaluation spec and shared metrics (MMD², energy distance, RMSE on DEGs, response fractions, ...) |
| `sciplex_interp/` | held-out-dose study: CellFlow with our two components, the condition response embedding, chemCPA variants, adjacent-dose references, dose sweeps and dose gain |
| `sciplex_standard/` | unseen-drug benchmark on sci-Plex 3 (chemCPA's processed data, DOLORIS's tasks): data, embedding, training of our model, CellFlow and chemCPA, scoring |
| `sciplex_tahoe/` | Tahoe-100M: streaming download, subset, split, and the benchmark in the same layout |
| `sciplex_doloris/` | PyTorch port of DOLORIS (diffusion baseline) with Uni-Mol drug embeddings |
| `sciplex_baselines/` | chemCPA adaptation (vendored model, Gaussian and negative-binomial likelihoods) |
| `sciplex_ablation/` | ablation arms, convergence and similarity analyses, tables and figures |
| `sciplex_analysis/` | pilot analysis of existing generators and the adjacent-dose audit |
| `experiments/` | pilot CellFlow and scVIDR baselines on the held-out-dose panel |
| `configs/` | frozen splits and every model configuration (`interp/`, `ablation/`, `standard_*`, `tahoe_*`) |
| `scripts/` | sci-Plex 3 download, raw-count h5ad and panel/spec builders |
| `slurm/<study>/` | SLURM job scripts and one submitter per study |
| `tests/` | unit tests (metrics, chemCPA, CellFlow components, DOLORIS port, embedding statistics) |

The main configurations are `configs/interp/cellflow_z70_lr3e4_mv10_t.json` (held-out doses) and
`configs/standard_ours_v1.json` (unseen drugs; `configs/tahoe_*` for Tahoe-100M).

## Environments

Several environments are used because the baselines pin incompatible stacks:

| environment | used for | install |
|---|---|---|
| main (Python 3.11) | data preparation, evaluation, chemCPA, figures | `pip install -r requirements-chemcpa.txt` |
| CellFlow (Python 3.12, JAX) | our model and CellFlow | `pip install -r experiments/cellflow/requirements.lock.txt` |
| Uni-Mol (`unimol_tools` 0.1.6, CPU torch) | drug embeddings for the unseen-drug benchmark and DOLORIS | separate venv plus pre-downloaded weights |
| scVIDR (optional) | pilot scVIDR baseline | see `experiments/scvidr/README.md` |

The job scripts find these through variables set in `slurm/<study>/defaults.sh`: `VENV` (default
`.venv`), `CELLFLOW_VENV`, `UNIMOL_VENV` and `UNIMOL_WEIGHTS` (default `envs/...`). Data paths default to
`data/` in the repository. Override any of them on the submit line.

The pinned CellFlow/JAX environment was run on 11 GB RTX 2080 Ti GPUs. On V100 nodes it failed to load
cuSPARSE and fell back to the CPU.

## Data

- **sci-Plex 3** (GEO GSE139944): `scripts/download_sciplex3.sh data/sciplex3` downloads and checksums the
  files. The `data` stage of `slurm/chemcpa/submit.sh` then builds the raw-count h5ad, the A549
  HDAC-inhibitor panel (`processed/a549_hdaci_v1.h5ad`) and the evaluation spec
  (`artifacts/eval_spec_v1/`). The split is frozen in `configs/split_v1.json`.
- **Unseen-drug benchmark**: chemCPA's public `sciplex_complete_middle_subset.h5ad`, placed at
  `data/sciplex3/chemcpa/`. The split is frozen in `configs/standard_split_v1.json`. The `prep` stage of
  `slurm/standard/submit.sh` writes the spec to `artifacts/standard_spec_v1/`.
- **Tahoe-100M** (CC0): streamed and subset by the first stages of `slurm/tahoe/submit.sh`. The splits are
  frozen in `configs/tahoe_split_v1.json` and `configs/tahoe_bench_split_v1.json`.

`artifacts/` holds only derived evaluation specs. It is not distributed and is rebuilt by the stages above.

## Running

All compute runs as SLURM jobs. Each `submit.sh` only calls `sbatch` and chains stages with
`--dependency=afterok`. Defaults live in `slurm/<study>/defaults.sh` and are overridden as `VAR=value`
arguments. Each submission writes its resolved configuration to an env file and passes that file to every
job. Submit from the repository root. Jobs request `--partition=cpu` or `--partition=gpu --gres=gpu:1`, so
edit the `#SBATCH` lines (or `GPU_FLAGS` in `slurm/ablation/defaults.sh`) to match your cluster.

```bash
# 1. data, chemCPA baselines and the frozen held-out-dose spec
slurm/chemcpa/submit.sh

# 2. held-out doses: condition response embedding, our model and CellFlow arms, chemCPA variants, dose sweeps
slurm/interp/submit.sh STAGES="teacher cellflow_train cellflow_test" VARIANTS="base z70_lr3e4_mv10_t"
slurm/interp/submit.sh STAGES="dose_axes dose_cellflow dose_chemcpa dose_collect dose_gain_collect"

# 3. unseen drugs (sci-Plex 3): prep, embeddings, our model / DOLORIS / CellFlow / chemCPA, scoring, report
slurm/standard/submit.sh

# 4. Tahoe-100M: download and subset, then the same benchmark
slurm/tahoe/submit.sh

# 5. DOLORIS on the held-out-dose panel, and the ablations
slurm/doloris/submit.sh
slurm/ablation/submit.sh
```

Each submitter's header lists its stages and dependencies. Training and generation skip finished work,
so a job that hits its time limit can be resubmitted. Outputs go to `results/<study>/`. Summary tables
that later stages read (for example the pilot CellFlow artifact index and per-condition metrics) are
written to `results/summary/<study>/`. Figures are drawn by CPU jobs from saved tables and profiles
only, so they can be redrawn without recomputation.

## Tests

```bash
python -m pytest tests
```

Tests that need an optional stack (torch/rdkit, CellFlow/JAX) or the built panel are skipped when it is
missing. `slurm/interp/tests.sbatch` and the `tests` stage of `slurm/doloris/submit.sh` run them as jobs.

## Third-party code

`sciplex_baselines/vendor/` contains an adapted copy of the chemCPA model under its original license (see
`chemCPA_LICENSE` and `chemCPA_NOTICE.md`). `sciplex_doloris/` ports the released DOLORIS code, and the
scPerturBench metrics in `sciplex_tahoe/scperturbench.py` follow that benchmark's implementation. Sources
and commits are cited in the module headers.
