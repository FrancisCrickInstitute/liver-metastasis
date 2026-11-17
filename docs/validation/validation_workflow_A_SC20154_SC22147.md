# Validation: workflow_A_SC20154_SC22147 (Fig 4D, 4E, 4F, Supp 4L, Supp 7C)

Environment: apptainer `r450.python310.ubuntu.22.04.v3.sif`, with R 4.5.0, Seurat 5.5.0, glmGamPoi 1.14.3, clusterProfiler 4.16.0, msigdbr 26.1.0 and ggplot2 4.0.3.
Runs used `slurm/render_figures.sh` (purl + Rscript).
Run root: `/nemo/stp/babs/working/boeings/projects/sahaie/rebecca.lee/506_mouse_liver_single_cell_SC20154_plus_SC22147/workdir/repo_validation_20261115/`.

## Jobs

| job | run dir | mode | result |
|---|---|---|---|
| 64067341 (first run, by lead) | – | saved_intermediate | failed: `config.R` safety check refused OUT_DIR under 506/workdir |
| 64067478 | `A_run3` | saved_intermediate | all PDFs written; scripts then stopped at an on-screen print (`x11()` not available) |
| **64067522** | **`A_run4`** | **saved_intermediate** | **all 4 figure scripts OK; this is the validated run** |
| 64067598 | – | recompute | cancelled while pending (24 h limit blocked by the maintenance reservation) |
| 64067881 | `A_recompute2` | recompute, steps 01–05 + figs | steps 01–03 OK (37,428 cells; 100 % matched to original cells); step 04 failed (`table()` bug), so later steps failed |
| 64068984 | `A_recompute3` | recompute from 04, using `ANNOTATED_RDS` from A_recompute2 | OK, but the DGE table was restricted to expressed genes (2·SD threshold differed) → fixed |
| 64072696 | – | recompute from 04 | cancelled while pending (maintenance) |
| **64072704** | **`A_recompute5`** | **recompute 04–05 + figs (`ANNOTATED_RDS` = A_recompute2 step-03 output)** | **OK; assessed below** |

## Per-panel verdict (saved_intermediate, job 64067522)

Side-by-side images (published | reproduced | original report figure): `compare_A_Fig4D.png`, `compare_A_Fig4E.png`, `compare_A_Fig4F.png`, `compare_A_SuppFig4L.png`, `compare_A_SuppFig7C.png`.

| panel | verdict | details |
|---|---|---|
| Fig 4D | **reproduced** | Same data, from `DGE.result.table.txt` contrast 10. Same 40 labelled genes, ±10 caps, colours and SD lines. Only the label positions differ (ggrepel). The published panel's font emphasis was a manual edit. |
| Fig 4E | **reproduced-with-differences** | Enrichment was **recomputed** from the saved 2023 DGE table with the gene sets as run: MSigDB h v6.1, c5.mf v5.2, c2.cp v5.2 (1329 sets), mapped to mouse with the release-89 HGNC→MGI table. All 11/11 terms match, with \|Δ −log10 FDR\| ≤ 0.16 versus the published values. Two adjacent pairs swap order (Antigen / Peptide antigen binding; KEGG antigen processing / EMT) because of near-ties. Colours and legend match. |
| Fig 4F | **reproduced-with-differences** | 19/20 terms, \|Δ\| ≤ 0.09. REACTOME_INTERFERON_SIGNALING appears in place of REACTOME_INTERFERON_GAMMA_SIGNALING: both have the same FDR at rank 9–10, so the tie is broken differently. Order within tied groups differs slightly. The digitised fallback (`REPRODUCE_PATH=digitised`) gives the published values exactly. |
| Supp 4L | **reproduced** | Redrawn from the saved V5 enrichment table (sheet `..._comp_23`). Terms, values and order are identical. Colours follow the published panel (red/green/blue); the report figure had used hue colours. |
| Supp 7C | **reproduced** | Same data, from `SC22147.DGE.table.V1.xlsx`. Same 40 labels, 2·SD colouring, axes and S100a9 emphasis. Label positions differ (ggrepel). |
| Supp 5K, Fig 4G, Fig 5K, Supp 6G/6J/6M | not in repo | – |

## Recompute (R 4.5 / Seurat 5 from CellRanger output, jobs 64067881 + 64072704)

- **QC:** 37,428 cells after filtering, identical to the original object. Per sample this ranges from 332 cells (LiverNormalM1R2) to 7,161 (SubcutM3R2).
- **Integration / clustering:** rPCA, CC_Difference regression, 30 PCs, resolution 0.4 gave **24** clusters; the original had 25. The expert annotation was imported through the original per-cell cluster IDs (100 % of cells matched), so cluster × sample counts equal the original table; for example, CD8pos counts in BackgroundLiverM3R1/R2 and LiverMetM3R1 are 569/163/885.
  - *Not assessed at this depth:* agreement between the new and original clusterings (ARI) and the new UMAP. The new embedding is not used by any panel in this workflow.
- **DGE:** glmGamPoi 1.14.3 on raw counts with the original cell selection reproduces the saved tables of all three pipeline generations. The 2023/2024 tables were made with glmGamPoi 1.2.0; with `max_lfc = Inf` the results agree.

| panel   | comparison                       |   genes_recomp |   genes_saved |   pearson_logFC |   max_abs_dlogFC |   DEG_saved |   DEG_recomp |   DEG_overlap |
|:--------|:---------------------------------|---------------:|--------------:|----------------:|-----------------:|------------:|-------------:|--------------:|
| Fig 4D  | DGE_CD8_Met_vs_LivNorm           |          32285 |         32285 |               1 |      4.98898e-07 |        4566 |         4566 |          4566 |
| Fig 4E  | DGE_Neutrophil_SubcutNL_vs_Met   |          32285 |         32285 |               1 |      6.07479e-06 |         257 |          257 |           257 |
| Fig 4F  | DGE_Neut_SubcutnoLiver_vs_Subcut |          32285 |         32285 |               1 |      5.16741e-06 |          64 |           64 |            64 |
| Supp 4L | DGE_Neut_LivMetM3_vs_scM3        |          32285 |         32285 |               1 |      3.95833e-06 |         276 |          276 |           276 |
| Supp 7C | DGE_Neutrophil_Met_vs_SubcutNL   |          32285 |         32285 |               1 |      6.07479e-06 |         257 |          257 |           257 |

- **Enrichment (gene sets as run):**

| panel   |   terms_published |   overlap |   max_abs_dlog10FDR | missing                                 | extra                             |
|:--------|------------------:|----------:|--------------------:|:----------------------------------------|:----------------------------------|
| Fig 4E  |                11 |        11 |               0.157 | []                                      | []                                |
| Fig 4F  |                20 |        19 |               0.091 | ['REACTOME_INTERFERON_GAMMA_SIGNALING'] | ['REACTOME_INTERFERON_SIGNALING'] |
| Supp 4L |                20 |        20 |               0.53  | []                                      | []                                |

- **Figures** (`A_recompute5/.../figures`):
  - Fig 4D, 4E, 4F and Supp 4L look like the saved-intermediate versions.
  - Supp 7C recompute has identical logFC and DEG status, but the MA x-axis (whole-dataset AggregateExpression) differs from the Seurat-4.0.5 values (r = 0.987, max Δ 0.8). This changes some x positions and 5 of the 40 x·logFC-ranked labels (Anxa1, Hist1h1e, Lsm4, Rps27a and Tnc in place of Ccl5, Dbi, H2-K1, Tsc22d3 and Wfdc21). Use the saved-intermediate path for the published panel.

## Changes made to the workflow folder in this validation loop

1. `config.R`
   - The safety check now allows OUT_DIR/WORK_DIR under `PROJECT_DIR/workdir` but still refuses the rest of PROJECT_DIR.
   - Added `MSIGDB_GMT_DIR`, `GENE_TABLE_R89` and `GENESET_SOURCE` (default `gmt2017`, i.e. the gene sets as run).
   - Added `ANNOTATED_RDS`, so a run can resume from an earlier step-03 output.
   - Opens a null PDF device in non-interactive Rscript runs (fixes `x11()` not available).
2. `R/functions.R`
   - `get_gene_sets()` reads the 2017 MSigDB GMTs (`reference_data/mysigdb_20170330`) and maps them to mouse (release-89 table); the msigdbr version is kept as an alternative.
   - Enrichment legend order/entries are fixed to GO_MF, Pathways, h_hallmark.
   - The S100a9 highlight no longer duplicates its label.
   - `test_de` drops the no-op per-cell `pseudobulk_by` if glmGamPoi rejects it.
3. `fig_4E_4F.qmd`
   - The default path now recomputes the enrichment from the saved 2023 DGE table and also writes the full term tables.
   - `REPRODUCE_PATH=digitised` is the fallback; `recompute` uses steps 04/05.
4. `04_dge_glmgampoi.qmd`
   - Fixed the `table()` bug.
   - Reads `ANNOTATED_RDS`.
   - Merges results with all genes and sets NA to 0, as run (needed for the 2·SD threshold).
   - `pseudobulk_by_cell = FALSE` (a no-op, documented).
5. `05_enrichment_hypergeometric.qmd` uses `GENESET_SOURCE`.
6. `README_workflow.md`: updated the panel table and the gene-set deviation note.
