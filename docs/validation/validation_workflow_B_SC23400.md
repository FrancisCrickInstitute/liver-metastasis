# Validation: workflow_B_SC23400 (SC23400 neutrophils; Fig 6C-F, 7A; Supp 6D, 6F, 7A, 7B)

Image: r450.python310.ubuntu.22.04.v3.sif (R 4.5.0, Seurat 5.5.0, SeuratObject 5.4.0, harmony 2.0.5, glmGamPoi 1.14.3,
clusterProfiler 4.16.0, msigdbr 26.1.0), via `slurm/render_figures.sh` (knitr::purl -> Rscript).

## Jobs
| Job | Run dir | Mode | Result |
|---|---|---|---|
| 64067339 | saved_intermediate | saved_intermediate | cancelled (first run) |
| 64067342 | /nemo/stp/babs/working/boeings/projects/sahaie/rebecca.lee/506_mouse_liver_single_cell_SC20154_plus_SC22147/workdir/repo_validation_20261115/saved_intermediate_run2 | saved_intermediate | 6C/6D failed (colour), 6F/7A/S6D/S6F failed after first PDF (X11) |
| 64067418 | /nemo/stp/babs/working/boeings/projects/sahaie/rebecca.lee/506_mouse_liver_single_cell_SC20154_plus_SC22147/workdir/repo_validation_20261115/B_run3 | saved_intermediate | all but fig_7A (my plot_ma syntax slip) |
| 64067479 | /nemo/stp/babs/working/boeings/projects/sahaie/rebecca.lee/506_mouse_liver_single_cell_SC20154_plus_SC22147/workdir/repo_validation_20261115/B_run4 | saved_intermediate | all 6 scripts OK |
| **64067565** | **/nemo/stp/babs/working/boeings/projects/sahaie/rebecca.lee/506_mouse_liver_single_cell_SC20154_plus_SC22147/workdir/repo_validation_20261115/B_run5** | saved_intermediate | **all 6 scripts OK (final; side-by-sides from this run)** |
| 64067534 | B_recompute1 | recompute | cancelled while pending (maintenance reservation vs 24 h limit) |
| 64067655 | /nemo/stp/babs/working/boeings/projects/sahaie/rebecca.lee/506_mouse_liver_single_cell_SC20154_plus_SC22147/workdir/repo_validation_20261115/B_recompute2 | recompute | steps 01-06 + 5/6 figures OK; fig_S6D failed (NA cluster names for 123 new cells) |
| **64068051** | **/nemo/stp/babs/working/boeings/projects/sahaie/rebecca.lee/506_mouse_liver_single_cell_SC20154_plus_SC22147/workdir/repo_validation_20261115/B_recompute3** | recompute (NEUTRO_INPUT=recomputed, 16 CPU / 200 GB / 6 h) | **all 12 steps OK, 23:23-23:43 (20 min)** |

## Per-panel verdict (saved_intermediate, B_run5)
| Panel | Verdict | Differences |
|---|---|---|
| Fig 6C | reproduced | identical UMAP coordinates, cluster colours and outliers; published panel restyled (axis labels, legend below). Shows BM + spleen as the published panel does. |
| Fig 6D | reproduced | identical percentages (Naive 0.4/4.0/76.7/18.8; SC 2.3/4.8/85.2/7.7; LM 10.4/29.8/43.6/16.2); legend placement/fonts differ (published made in another tool). |
| Fig 6E | reproduced-with-differences | same coordinates and phase calls; over-plotting order of points differs slightly from the original report (published is G1-dominated in the tail, ours more mixed). |
| Fig 6F | reproduced | same genes/order (Lyz2 omitted as published), same dot sizes/colours; labels added in figure assembly ("Early/Late" bars, larger fonts). |
| Fig 7A | reproduced | identical points, thresholds (±1 SD lines) and labelled genes as the original report; label positions differ (ggrepel); published enlarges S100a9 (we add it as a label). |
| Supp 6D | reproduced-with-differences | same dot pattern and row order (Neutrophil 1 top); gene list now matches the published panel (Lyz2 kept; Arhgdib and Fth1 removed); colour bar max differs (Seurat scaling over 4 groups, legend 0-1.2 vs published 0-0.9 relabelled). Uses BM + spleen cells as run. |
| Supp 6F | reproduced | identical 14 terms and values (E2F +20.10 ... TNFa/NF-kB −38.81); published relabels term names (e.g. "TNFa signalling via NF-kB") and axis title. |
| Supp 7A | reproduced | identical points; published shows fewer labels (crop and manual removal); original report shows mt-Nd4l, ours drops it (ggrepel overlap limit). |
| Supp 7B | reproduced | identical pattern, Lyz2 omitted as published. |
| Supp 6E | not in repo | no code / h5ad in 554/560/608. |
| Supp 6P/Q | not in repo | no code (scanpy). |

Side-by-side PNGs (published | reproduced | original report) were saved as artifacts `sidebyside_<panel>.png`.

## Full recompute (B_recompute3) vs original
- 554 rebuild from CellRanger: same QC'd cell numbers per sample as the original (LMLB 2875, LMBM 3018, LMSP 15268, SCBM 2348, SCSP 13676, NormBM 8739, NormSP 18930); 12 clusters at res 0.2 (original 14). Original neutrophil clusters C1/C5/C10/C7 map onto recomputed clusters 1, 6, 7 (selected by >50 % barcode overlap) -> 15,274 neutrophils (original 15,259; LMLB 31 cells dropped).
- 560 rebuild: 5 clusters (original 4); recomputed cluster ids agree with the expert table for 78.5 % of cells, so names were transferred by barcode (15,151 shared cells) and the 123 new cells got the majority name of their recomputed cluster. UMAP has the same topology, rotated/flipped.
- Cluster x sample counts (spleen % N1/N2/N3/N4): NormSP 1.0/4.0/76.5/18.5, SCSP 2.5/4.8/85.3/7.5, LMSP 12.0/29.6/42.8/15.6 (original 0.4/4.0/76.7/18.8; 2.3/4.8/85.2/7.7; 10.4/29.8/43.6/16.2). Table: `cluster_sample_counts_recompute_vs_original_B.csv`.
- Cell-cycle phase agreement on shared cells: 91.0 % (gene list replaced: Seurat cc.genes.updated.2019 instead of the lab DB lists).
- DGE (glmGamPoi 1.14.3 vs 1.12.2; cells differ slightly):

| comparison           |   n_genes |   pearson_logFC |   spearman_logFC |   orig_up |   recomp_up |   jaccard_up |   orig_down |   recomp_down |   jaccard_down |
|:---------------------|----------:|----------------:|-----------------:|----------:|------------:|-------------:|------------:|--------------:|---------------:|
| DGE_SCSP_vs_NormSP   |     14893 |           0.975 |            0.968 |       606 |         608 |        0.927 |        1548 |          1552 |          0.866 |
| DGE_LMSP_vs_NormSP   |     11822 |           0.955 |            0.948 |       602 |         620 |        0.821 |         500 |           509 |          0.893 |
| DGE_LMSP_vs_SCSP     |     14933 |           0.957 |            0.944 |      1942 |        2093 |        0.793 |         724 |           748 |          0.907 |
| DGE_SCBM_vs_NormBM   |     12231 |           0.971 |            0.968 |       314 |         288 |        0.852 |         188 |           182 |          0.897 |
| DGE_LMBM_vs_NormBM   |     12324 |           0.949 |            0.948 |      1491 |        1741 |        0.784 |         618 |           643 |          0.882 |
| DGE_LMBM_vs_SCBM     |     10742 |           0.948 |            0.96  |       392 |         453 |        0.76  |         308 |           318 |          0.83  |
| DGE_NormSP_vs_NormBM |     12672 |           0.972 |            0.976 |      2838 |        2847 |        0.921 |        1319 |          1299 |          0.924 |
| DGE_SCSP_vs_SCBM     |     14747 |           0.98  |            0.978 |      1080 |        1086 |        0.944 |        1227 |          1216 |          0.921 |
| DGE_LMSP_vs_LMBM     |     11515 |           0.946 |            0.951 |       905 |         883 |        0.832 |         600 |           631 |          0.808 |

- Hallmark enrichment (msigdbr 26.1.0 vs BABS DB table):

| comparison         |   top_terms_orig |   top_terms_recomp |   overlap |   pearson_log10FDR |
|:-------------------|-----------------:|-------------------:|----------:|-------------------:|
| DGE_LMSP_vs_NormSP |               14 |                 13 |        12 |              0.999 |
| DGE_LMBM_vs_NormBM |               15 |                 16 |        14 |              0.999 |

  LMSP vs NormSP: E2F +19.31 (orig +20.10), G2M +17.29 (+15.73), mitotic spindle +8.60 (+7.97), TNFa/NF-kB −37.89 (−38.81).

Verdict recompute: **reproduced-with-differences** (same biology and panel content; UMAP orientation, cluster count and small count/statistic differences as listed).

## Changes made to the workflow in this round
1. `R/functions.R::read_design` - comment lines are now dropped explicitly; `comment.char = "#"` had truncated every hex colour (cause of "Unknown colour name").
2. `R/functions.R::show_plot` added; bare plot objects at chunk ends replaced by `show_plot(p)` in all fig_*.qmd (cause of "X11 is not available" under Rscript).
3. `fig_S6F_hallmark_barplot.qmd` - saved sheet holds all terms; now keeps top 10 per direction as run (previously 19 bars).
4. `R/functions.R` MA/volcano - ggrepel default `max.overlaps = 10` (as original) instead of `Inf`.
5. `R/functions.R::plot_umap` - points ordered by cell barcode (as the original merge()).
6. `design/neutrotime_genes.tsv` - `use_in_S6D = FALSE` for Arhgdib and Fth1 (absent from the published Supp 6D).
7. `02_subset...qmd` - in recompute mode, original clusters C1/C5/C10/C7 are translated to recomputed cluster ids by barcode overlap with the saved 554 object.
8. `04_import...qmd` - cells absent from the original object get the majority original name of their recomputed cluster.
9. `01`/`03` - `split()` applied explicitly to the sketch assay; `R/functions.R::read_count_txt` reads the basedata text files with automatic row names.
10. README deviation 11 and a fig_S6D comment updated (no effect on outputs; after B_run5).
