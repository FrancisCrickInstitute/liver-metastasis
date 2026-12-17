"""

Plot gene expression per cell type
Colorscale vmin is always 0, vmax is specified

Usage
-----
    import scanpy as sc
    from violin_expression_plot import plot_genes

    adata = sc.read_h5ad("your_file.h5ad")
    plot_genes(
        adata,
        genes=["IL6"],
        cell_type_key="cell_type",   # column in adata.obs
        out_dir="./figures",
    )

Key parameters (all passed through plot_genes -> plot_gene_violin):
    vlim           : (0, vmax) — vmin is always 0; pass vlim=(0, X) to fix vmax
                     across genes for a shared scale
    figsize        : (width, height) in inches, default (7, 4)
    dpi            : output resolution, default 300
    violin_width   : max half-width of violin body (x-axis units), default 0.35
    dot_size       : scatter dot size (pts^2), default 6
    dot_alpha      : dot transparency 0-1, default 0.6
    dot_jitter     : horizontal jitter half-width, default 0.08
    max_dots_per_group : subsample cap per group, default 500
    save_svg       : also save an SVG alongside the PNG, default False
    layer          : use a named layer instead of adata.X
    use_raw        : use adata.raw instead of adata.X
"""

from __future__ import annotations

import os
import numpy as np
import pandas as pd
import matplotlib
matplotlib.rcParams["svg.fonttype"] = "none"
import matplotlib.pyplot as plt
from matplotlib.colors import Normalize, LinearSegmentedColormap
from matplotlib.cm import ScalarMappable
from scipy import sparse
from scipy.stats import gaussian_kde


def _make_grey_purples_cmap(n=256):
    
    purples = plt.cm.Purples(np.linspace(0.15, 1.0, n))  
    grey_rgb = np.array([0xBE / 255, 0xBE / 255, 0xBE / 255, 1.0])
    colors = np.zeros((n, 4))
    for i in range(n):
        t = i / (n - 1)
        colors[i] = (1 - t) * grey_rgb + t * purples[i]
    return LinearSegmentedColormap.from_list("GreyPurples", colors, N=n)


GREY_PURPLES = _make_grey_purples_cmap()


# --------------------------------------------------------------------------- #
# helpers
# --------------------------------------------------------------------------- #
def _get_expression_vector(adata, gene: str, layer=None, use_raw=False) -> np.ndarray:
    """Return a 1-D float array of expression for one gene."""
    src = adata.raw if (use_raw and adata.raw is not None) else adata
    X = (adata[:, gene].layers[layer] if layer is not None else src[:, gene].X)
    if sparse.issparse(X):
        X = X.toarray()
    return np.asarray(X, dtype=float).ravel()


def _cell_type_order(adata, key: str) -> list[str]:
    """Preserve categorical order if present, else order of first appearance."""
    col = adata.obs[key]
    if isinstance(col.dtype, pd.CategoricalDtype):
        return list(col.cat.categories)
    return list(dict.fromkeys(col.astype(str)))


def _draw_violin_manual(ax, vals, pos, width, color, alpha, min_cells=3):
    """
    Draw a single KDE-based violin at x=pos.
    Falls back to a thin line stub for groups with too few non-zero values.
    """
    nonzero = vals[vals > 0]
    if len(nonzero) < min_cells:
        if len(vals) > 0:
            ax.plot([pos, pos], [vals.min(), vals.max()],
                    color=color, lw=0.8, alpha=alpha, zorder=2)
        return
    kde = gaussian_kde(vals, bw_method="scott")
    y_grid = np.linspace(vals.min(), vals.max(), 300)
    density = kde(y_grid)
    density = density / density.max() * (width / 2)
    ax.fill_betweenx(
        y_grid, pos - density, pos + density,
        facecolor=color, edgecolor="white",
        linewidth=0.4, alpha=alpha, zorder=2,
    )


def _add_inset_legend(ax, cmap, vmin, vmax,
                      title="Average expression", n_ticks=4):
    legend_box = ax.inset_axes([0.005, 0.525, 0.155, 0.47])
    legend_box.set_facecolor("white")
    legend_box.patch.set_alpha(0.5)
    for sp in legend_box.spines.values():
        sp.set_edgecolor("#AAAAAA")
        sp.set_linewidth(0.7)
    legend_box.set_xticks([])
    legend_box.set_yticks([])
    legend_box.set_zorder(3)

    inset = ax.inset_axes([0.018, 0.575, 0.021, 0.33])
    inset.set_zorder(4)

    norm = Normalize(vmin=vmin, vmax=vmax)
    sm = ScalarMappable(norm=norm, cmap=cmap)
    sm.set_array([])
    cbar = plt.colorbar(sm, cax=inset, orientation="vertical")

    tick_vals = np.linspace(vmin, vmax, n_ticks)
    cbar.set_ticks(tick_vals)
    cbar.set_ticklabels([f"{v:.2f}" for v in tick_vals])
    cbar.ax.tick_params(labelsize=6, length=2, colors="#404040", pad=2)
    cbar.ax.yaxis.set_ticks_position("right")

    cbar.outline.set_edgecolor("#888888")
    cbar.outline.set_linewidth(0.8)

    # Title sits above the colorbar with extra vertical room
    inset.set_title(title, fontsize=6, color="#404040", pad=5, loc="left")


# --------------------------------------------------------------------------- #
# core plot
# --------------------------------------------------------------------------- #
def plot_gene_violin(
    adata,
    gene: str,
    cell_type_key: str = "cell_type",
    layer=None,
    use_raw: bool = False,
    out_dir: str = ".",
    dpi: int = 300,
    cmap=GREY_PURPLES,
    figsize=(7, 4),
    vlim=None,                       # vmin is always 0
    max_dots_per_group: int = 500,
    dot_size: float = 6,
    dot_alpha: float = 0.6,
    dot_jitter: float = 0.08,
    violin_width: float = 0.35,
    violin_alpha: float = 0.85,
    seed: int = 0,
    save_svg: bool = False,
    title: str = None,               # optional plot title, centred at top
) -> str:
    """Plot one gene; return path to saved PNG."""
    src = adata.raw if (use_raw and adata.raw is not None) else adata
    if gene not in src.var_names:
        raise ValueError(f"Gene {gene!r} not found in var_names.")

    expr = _get_expression_vector(adata, gene, layer=layer, use_raw=use_raw)
    ct = adata.obs[cell_type_key].astype(str).to_numpy()
    order = _cell_type_order(adata, cell_type_key)

    df = pd.DataFrame({"cell_type": ct, "expression": expr})
    means = df.groupby("cell_type")["expression"].mean().reindex(order)

    # ---- color mapping: vmin always 0 ----
    vmin = 0.0
    if vlim is not None:
        vmax = vlim[1]
    else:
        vmax = float(means.max())
    if vmax <= vmin:
        vmax = vmin + 0.5
    norm = Normalize(vmin=vmin, vmax=vmax)
    colors = {c: cmap(norm(m)) for c, m in means.items()}

    # ---- figure ----
    fig, ax = plt.subplots(figsize=figsize)
    positions = np.arange(len(order))
    rng = np.random.default_rng(seed)

    for i, c in enumerate(order):
        vals = df.loc[df["cell_type"] == c, "expression"].values
        col = colors[c]

        # violin body
        _draw_violin_manual(ax, vals, pos=i, width=violin_width,
                            color=col, alpha=violin_alpha)

        # jittered dots
        plot_vals = vals
        if len(plot_vals) > max_dots_per_group:
            plot_vals = rng.choice(plot_vals, max_dots_per_group, replace=False)
        jitter = (rng.random(len(plot_vals)) - 0.5) * 2 * dot_jitter
        ax.scatter(
            i + jitter, plot_vals,
            s=dot_size, c=[col], alpha=dot_alpha,
            edgecolors="none", linewidths=0, zorder=3,
        )

    # ---- axes styling: ggplot2 theme_bw ----
    ax.set_xticks(positions)
    ax.set_xticklabels(
        order, rotation=90, ha="right", va="top",
        fontsize=7.5, color="#404040",
    )
    if title is not None:
        ax.set_title(title, fontsize=9, color="#404040", loc="center")
    ax.set_ylabel(f"Log1p {gene} gene expression", fontsize=9, color="#404040")
    ax.set_xlabel("")
    ax.tick_params(axis="y", labelsize=8, colors="#404040", length=3, width=0.7)
    ax.tick_params(axis="x", length=0)

    ax.set_facecolor("white")
    fig.patch.set_facecolor("white")
    ax.grid(True, axis="y", color="#CCCCCC", linewidth=0.8, zorder=0)
    ax.set_axisbelow(True)

    ax.spines["top"].set_visible(False)
    ax.spines["right"].set_visible(False)
    ax.spines["left"].set_color("#999999")
    ax.spines["left"].set_linewidth(0.8)
    ax.spines["bottom"].set_color("#999999")
    ax.spines["bottom"].set_linewidth(0.8)

    ax.set_xlim(-0.7, len(order) - 0.3)

    # ---- inset legend ----
    _add_inset_legend(ax, cmap, vmin, vmax)

    fig.tight_layout()

    os.makedirs(out_dir, exist_ok=True)
    out_png = os.path.join(out_dir, f"{gene}_violin.png")
    fig.savefig(out_png, dpi=dpi, bbox_inches="tight", facecolor="white")
    if save_svg:
        fig.savefig(
            os.path.join(out_dir, f"{gene}_violin.svg"),
            bbox_inches="tight", facecolor="white",
        )
    plt.close(fig)
    return out_png


def plot_genes(adata, genes, **kwargs) -> list[str]:
    """
    Loop over a list of genes, calling plot_gene_violin for each.
    Skips genes not found in adata.var_names with a warning.
    Returns list of saved PNG paths.
    """
    paths = []
    for g in genes:
        try:
            p = plot_gene_violin(adata, g, **kwargs)
            print(f"  saved: {p}")
            paths.append(p)
        except ValueError as e:
            print(f"  [skip] {e}")
    return paths
