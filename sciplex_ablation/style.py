"""Figure style for the ablation figures: sans-serif text, black axes with outward ticks, no grid, no titles.
Figures are drawn at the width they take on a page (text width 6.5 in) with 8 pt text and written as vector
PDF and 300-dpi PNG. Liberation Sans (Arial metrics) is used when $FONT_DIR holds it, else DejaVu Sans.
"""
from __future__ import annotations

import os
from pathlib import Path

REPO = Path(__file__).resolve().parents[1]
FONT_DIR = Path(os.environ.get("FONT_DIR", REPO / "envs" / "fonts" / "liberation"))
FONT_FILES = ["LiberationSans-Regular.ttf", "LiberationSans-Bold.ttf", "LiberationSans-Italic.ttf",
              "LiberationSans-BoldItalic.ttf"]

# Method colours; references (adjacent-dose mixture, replicate wells) are neutral grey/black.
OURS = "#C41230"
CELLFLOW = "#043673"
CHEMCPA = "#008F91"
DOLORIS = "#CC79A7"
REFERENCE = "#8C8C8C"
MEASURED = "#000000"
MEASURED_FILL = "#D9D9D9"

# The condition response embedding the model uses on held-out doses (written by the interp teacher stage).
TEACHER = REPO / "results" / "interp" / "teacher" / "autodec.npz"

TEXT_W = 6.5   # in
BASE = 8       # pt
SMALL = 7


def setup_mpl():
    import matplotlib
    matplotlib.use("Agg")
    import matplotlib.pyplot as plt
    from matplotlib import font_manager
    family = "DejaVu Sans"
    if all((FONT_DIR / f).exists() for f in FONT_FILES):
        for f in FONT_FILES:
            font_manager.fontManager.addfont(str(FONT_DIR / f))
        family = "Liberation Sans"
    else:
        print(f"warning: Liberation Sans not found in {FONT_DIR}; falling back to {family}", flush=True)
    plt.rcParams.update({
        "font.family": family, "font.size": BASE, "mathtext.fontset": "cm",
        "axes.labelsize": BASE, "axes.titlesize": BASE, "xtick.labelsize": SMALL, "ytick.labelsize": SMALL,
        "legend.fontsize": SMALL, "legend.frameon": False, "legend.handletextpad": 0.5,
        "legend.borderaxespad": 0.2, "legend.columnspacing": 1.2, "legend.labelspacing": 0.3,
        "axes.linewidth": 0.6, "axes.edgecolor": "black", "axes.labelcolor": "black", "text.color": "black",
        "axes.spines.top": False, "axes.spines.right": False, "axes.grid": False, "axes.axisbelow": True,
        "axes.labelpad": 3,
        "xtick.direction": "out", "ytick.direction": "out", "xtick.major.size": 2.5, "ytick.major.size": 2.5,
        "xtick.major.width": 0.6, "ytick.major.width": 0.6, "xtick.minor.size": 1.5, "ytick.minor.size": 1.5,
        "xtick.minor.width": 0.5, "ytick.minor.width": 0.5, "xtick.color": "black", "ytick.color": "black",
        "xtick.major.pad": 2, "ytick.major.pad": 2,
        "lines.linewidth": 1.2, "lines.markersize": 4, "errorbar.capsize": 0, "hatch.linewidth": 0.5,
        "figure.facecolor": "white", "axes.facecolor": "white", "savefig.facecolor": "white",
        "pdf.fonttype": 42, "ps.fonttype": 42, "svg.fonttype": "none",
    })
    return plt
