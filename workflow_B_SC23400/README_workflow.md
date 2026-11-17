# Workflow B: SC23400 neutrophils (4434 model; spleen and bone marrow; naive, SC-met, LM)

Panels: **Fig 6C, 6D, 6E, 6F, 7A; Supp Fig 6D, 6F, 7A, 7B**. Not in repo: Supp 6E, Supp 6P/6Q
([fig_not_in_repo_S6E_S6PQ.md](fig_not_in_repo_S6E_S6PQ.md)).

Source projects (read-only): 554 `/nemo/stp/babs/working/boeings/projects/sahaie/rebecca.lee/554_scRNAseq_Melanoma_Hepatocytes_SC23400/` and 560 `/nemo/stp/babs/working/boeings/projects/sahaie/rebecca.lee/560_scRNAseq_Neutrophil_subclustering_of_554_Melanoma_Hepatocytes_SC23400/`.
All parameters are **as run**; `# NOTE (as run): ...` marks places where the code differs from the Methods text.

## Step graph

```
00_cellranger (cellranger multi 7.2.0, Flex, LEE6634A1)
   └─ per_sample_outs/<id>/count/sample_filtered_feature_bc_matrix
        └─ 01_build_SC23400_object.qmd ........ 554 object (QC, sketch, Harmony, res 0.2, 20 PCs)
             └─ 02_subset_neutrophils_554_to_560.qmd ... clusters C1,C5,C10,C7; LMLB dropped
                  └─ 03_build_neutrophil_object.qmd ..... 560 object (same steps as 01)
                       └─ 04_import_cluster_annotation.qmd ... Neutrophil_1-4 names/colours (design table)
                            ├─ fig_6C_6E_umaps.qmd                         -> Fig 6C, 6E
                            ├─ fig_6D_cluster_percent_barchart.qmd         -> Fig 6D
                            ├─ fig_6F_S7B_neutrotime_dotplots_by_condition -> Fig 6F, Supp 7B
                            ├─ fig_S6D_neutrotime_dotplot_by_cluster.qmd   -> Supp 6D
                            └─ 05_dge_glmGamPoi.qmd (9 comparisons)
                                 ├─ fig_7A_S7A_MA_volcano.qmd              -> Fig 7A, Supp 7A
                                 └─ 06_enrichment_hallmark.qmd
                                      └─ fig_S6F_hallmark_barplot.qmd      -> Supp 6F
```

Two tiers (switch `REPRO_MODE`):
- `saved_intermediate` (default): figure scripts read the ORIGINAL saved objects/tables (paths in `config.R`) and only redraw.
- `recompute`: run 01-06 first; figure scripts then read `WORK_DIR` outputs.

Quarto sources are in `quarto/`, the same code as Jupyter notebooks in `notebooks/`; both run from this folder (`config.R`, `R/`, `design/`).

Run: `cd workflow_B_SC23400; OUT_DIR=/scratch/figs WORK_DIR=/scratch/work quarto render quarto/fig_7A_S7A_MA_volcano.qmd`
(or `Rscript -e 'quarto::quarto_render("fig_7A_S7A_MA_volcano.qmd")'`). Outputs never go into the source projects (`config.R` checks this).

## Inputs / outputs per step

| Step | Inputs | Outputs |
|---|---|---|
| 00_cellranger | FASTQ (flowcell 231218_A01366_0496_BHVWMJDSX7), mm10-2020-A, Mouse probe set v1.0 | `554/FASTQ_files/LEE6634A1/outs` |
| 01 | `CELLRANGER_DIR`, design/samples_SC23400_554.tsv, design/clusters_SC23400_554.tsv | `WORK_DIR/SC23400.recomputed.rds` |
| 02 | 01 output or `SAVED_SEURAT_554` | `WORK_DIR/neutro_C1C5C10C7_counts.rds` |
| 03 | `SAVED_NEUTRO_MATRIX_DIR` (original txt) or 02 output, design/samples_neutro_560.tsv | `WORK_DIR/subsetneutroSC23400.recomputed.rds` |
| 04 | 03 output, design/clusters_neutro_560.tsv, `SAVED_SEURAT_560` (barcode-level name transfer) | same rds, with clusterName/clusterColor/sampleColor |
| 05 | 04 output, design/dge_comparisons_560.tsv | `WORK_DIR/dge/<name>.csv` |
| 06 | 05 output, msigdbr Hallmarks | `WORK_DIR/enrichment/<name>.hallmark.(all|top10).csv` |
| fig_* | saved intermediates or WORK_DIR | PDFs in `OUT_DIR` |

## Panel → script

See [panel_index_workflow_B_SC23400.csv](panel_index_workflow_B_SC23400.csv) (script, input object, output PDF, published source
file, reproduce path, intermediate file, expected match).

| Panel | Script | Saved intermediate | Expected match |
|---|---|---|---|
| Fig 6C | fig_6C_6E_umaps.qmd | 560 SeuratV5.obj.Rds (UMAP_1/2, clusterName) | exact |
| Fig 6D | fig_6D_cluster_percent_barchart.qmd | 560 cell-number xlsx | exact % |
| Fig 6E | fig_6C_6E_umaps.qmd | 560 SeuratV5.obj.Rds (Phase) | exact |
| Fig 6F | fig_6F_S7B_neutrotime_dotplots_by_condition.qmd | 560 SeuratV5.obj.Rds | exact |
| Fig 7A | fig_7A_S7A_MA_volcano.qmd | saved 560 DGE results (`SAVED_OBIO_560`) | exact points |
| Supp 6D | fig_S6D_neutrotime_dotplot_by_cluster.qmd | 560 SeuratV5.obj.Rds | exact |
| Supp 6F | fig_S6F_hallmark_barplot.qmd | 560 DGE.cat.enrichment xlsx | exact |
| Supp 7A | fig_7A_S7A_MA_volcano.qmd | saved 560 DGE results (`SAVED_OBIO_560`) | exact points |
| Supp 7B | fig_6F_S7B_neutrotime_dotplots_by_condition.qmd | 560 SeuratV5.obj.Rds | exact |
| Supp 6E, 6P/Q | – | not in repo | – |

## Sample labels

| CellRanger id | sampleName | figure label |
|---|---|---|
| 12_Norm_SP | NormSP | Naive spleen |
| 9_SC_SP | SCSP | Spleen (SC present) |
| 5_LM_SP | LMSP | Spleen (LM present) |
| 11_Norm_BM | NormBM | Naive BM |
| 8_SC_BM | SCBM | SC BM |
| 4_LM_BM | LMBM | LM BM |

## Deviations (as run vs Methods / legends) and replacements

1. Mito cut-off 10 % or 15 % per sample (Methods: 12.5 %).
2. 20 PCs for PCA/Harmony/UMAP (Methods: 30).
3. No cell-cycle regression in the saved objects (`vars.to.regress` empty); CC_Difference regression was only applied to a temporary copy during QC.
4. Harmony batches = per-sample layers (meta_TumorState/meta_Organ not passed).
5. Sketch size = min(50000, number of genes): 19,059 cells in 554; all 15,259 cells in 560.
6. Fig 6C, 6E and Supp 6D include bone-marrow cells (legend: splenic). Spleen-only variants are written as extra PDFs.
7. Fig 6D is redrawn from the cell-count table (no report figure).
8. DGE: glmGamPoi with one pseudobulk label per cell (= cell-level test); n = 1 CellRanger sample per condition (legend n = 5).
9. Up/Down = padj < 0.05, no logFC threshold; MA dashed lines = ±1 SD of logFC; MA x-axis = log1p(CP10k) of summed counts (labelled "log10").
10. Enrichment: Hallmarks only, hypergeometric, no explicit universe, pvalueCutoff 0.5, top 10 per direction. Saved table has mislabelled 'direction'/'comparison' columns.
11. Lyz2 removed from Fig 6F / Supp 7B gene lists (as published), kept in Supp 6D; Arhgdib and Fth1 removed from Supp 6D (as published). Gene flags in `design/neutrotime_genes.tsv`.
12. 554 → 560 subsetting script was not saved; reconstructed in step 02 (cell counts verified).
13. Replacements in this code: cell-cycle genes = Seurat cc.genes.updated.2019 in mouse case (original: internal database lists); Hallmarks = msigdbr (original: internal MSigDB copy); all steps are written out explicitly in `R/functions.R`; the saved results object is read with `load()` + `attr()` (no package needed).
14. Sample colours: `design/samples_neutro_560.tsv` uses the colours stored in the saved object (as run); 560 `design/sampleAnnotation.txt` assigns the SC/Norm colours differently.
