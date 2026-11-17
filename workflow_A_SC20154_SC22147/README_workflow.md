# workflow_A_SC20154_SC22147

Minimal, readable code supplement for the single-cell panels derived from the SC20154 + SC22147
mouse liver-metastasis scRNA-seq (10 libraries, 4434 melanoma model).
It targets one environment: the apptainer image **R 4.5.0 + python 3.10** (`r450.python310.ubuntu.22.04.def`), with packages listed in `packages.txt`.

All original data are read-only inputs on NEMO, configured in `config.R`.
Every output goes to `OUT_DIR` (figures, default `output/figures/`) and `WORK_DIR` (intermediates, default `output/work/`).
Neither is inside a tracked folder, and `config.R` refuses to write into `PROJECT_DIR`.

## Step graph

```
00_cellranger (as run, documentation only)
   └─ FASTQ_files/<limsID>/outs/filtered_feature_bc_matrix   [read-only]
        │
01_qc_object_build.qmd ──► WORK_DIR/01_sample_list.rds
02_integration_clustering.qmd ──► WORK_DIR/02_integrated.rds
03_annotation_import.qmd (design/clusters.tsv, design/samples.tsv) ──► WORK_DIR/03_annotated.rds
04_dge_glmgampoi.qmd (design/dge_comparisons.tsv) ──► WORK_DIR/dge/<DGE>.tsv
05_enrichment_hypergeometric.qmd ──► WORK_DIR/enrichment/<DGE>.{all,top10}.tsv
        │                                   ▲
        ▼                                   │ REPRODUCE_PATH=recompute
fig_4D.qmd, fig_4E_4F.qmd, fig_S4L.qmd, fig_S7C.qmd ──► OUT_DIR/*.pdf
        ▲
        │ REPRODUCE_PATH=saved_intermediate (default)
original saved tables in PROJECT_DIR (read-only; paths in config.R)
```

## Inputs and outputs per step

| step | inputs | outputs |
|---|---|---|
| 00_cellranger | FASTQs (SC20154 / SC22147 flowcells) | `FASTQ_files/<limsID>/outs/` (already exists; not re-run) |
| 01 | `CELLRANGER_DIR`, `design/samples.tsv` | `01_sample_list.rds`: filtered, log-normalised, CC-scored per-sample objects |
| 02 | `01_sample_list.rds` | `02_integrated.rds`: rPCA-integrated, CC_Difference-regressed, PCA 30, UMAP, clusters (res 0.4) |
| 03 | `02_integrated.rds`, `design/clusters.tsv`, `design/samples.tsv`, optionally `ORIG_SEURAT_V5` (cell→cluster map) | `03_annotated.rds` with clusterName/clusterColor/sampleColor/cluster_sample |
| 04 | `03_annotated.rds`, `design/dge_comparisons.tsv` | `dge/<name>.tsv` (gene, logFC, padj, lg10p, avg_intensity) |
| 05 | `dge/*.tsv`, msigdbr | `enrichment/<name>.all.tsv`, `.top10.tsv` |
| fig_* | saved tables (default) or `dge/`, `enrichment/` | PDFs in `OUT_DIR` |

Quarto sources are in `quarto/`, the same code as Jupyter notebooks in `notebooks/`; both run from this folder (`config.R`, `R/`, `design/`).

Render one figure (from this folder): `OUT_DIR=/scratch/out REPRODUCE_PATH=saved_intermediate quarto render quarto/fig_4D.qmd`
Render everything: `quarto render quarto/` (book output in `quarto/output/_book`). Quarto writes temporary `*_files/` folders next to the qmd files; these are git-ignored.

## Panel → script

| panel | script | default input (saved intermediate) | output PDF | expected match |
|---|---|---|---|---|
| Fig 4D | `fig_4D.qmd` | saved merged DGE table (`DGE_TABLE_V5_FULL`, contrast 10) | `Fig4D_volcano_CD8_LM_vs_naive_liver.pdf` | exact data; repel layout approximate |
| Fig 4E | `fig_4E_4F.qmd` | saved 2023 DGE table (`DGE_TABLE_S4_2023`), enrichment recomputed with the 2017 MSigDB GMTs as run; fallback `REPRODUCE_PATH=digitised` | `Fig4E_enrichment_neutrophils_SC_vs_LM.pdf` | 11/11 terms, \|Δ −log10 FDR\| ≤ 0.16 |
| Fig 4F | `fig_4E_4F.qmd` | same | `Fig4F_enrichment_neutrophils_SCwithoutLM_vs_SCwithLM.pdf` | 19/20 terms, \|Δ\| ≤ 0.09 |
| Supp 4L | `fig_S4L.qmd` | saved Seurat-5 enrichment table (`ENR_TABLE_V5_2026`) | `SuppFig4L_enrichment_neutrophils_LM_vs_SCwithLM.pdf` | exact |
| Supp 7C | `fig_S7C.qmd` | saved 2024 DGE table (`DGE_TABLE_S4_2024`) | `SuppFig7C_MA_neutrophils_LM_vs_SC.pdf` | exact data; repel layout approximate |
| Supp 5K (Il6 violin) | **not in repo** | no report figure in 506; probably exported from the SC22147 Shiny FeatureView app | – | – |
| Fig 4G, Fig 5K, Supp 6G, 6J, 6M (scanpy panels on 4434 data) | **not in repo** | produced outside this analysis (scanpy) | – | – |

Every DGE panel also writes a companion volcano or MA plot, following the project convention of always drawing both.

## Deviations (as run vs Methods / legends)

1. **Software:** Fig 4E/4F (2023-08-31) and Supp 7C (2024-10) were produced with R 4.0.3, Seurat 4.0.5, glmGamPoi 1.2.0 and clusterProfiler 3.18.1. Only Fig 4D and Supp 4L used R 4.3.1, Seurat 5.0.0 and glmGamPoi 1.12.2, as stated in the Methods.
2. **Mitochondrial cutoff:** 12.5 % for SC20154 samples, 10 % for SC22147 samples (`design/samples.tsv`).
3. **Integration:** rPCA anchors (Seurat 4, 30 dims) followed by `ScaleData(vars.to.regress = "CC_Difference")`, PCA 30, UMAP 1:30, Louvain at resolution 0.4. All later objects reuse this embedding and these clusters.
4. **Cell-level DGE:** glmGamPoi with a unique pseudobulk label per cell, so there is no sample-level aggregation. 2 samples per group (1 per experiment).
5. **Fig 4D naive group:** the typo `CD8pos_LiverNormalM1R` drops LiverNormalM1R2.
6. **DEG rules differ:** 2023/2024 used |logFC| > 2·SD & padj < 0.05 for colours and enrichment. V5 used logFC ≷ 0 & padj < 0.05, with dashed lines at ±1·SD.
7. **Enrichment** is a hypergeometric test (clusterProfiler::enricher; pvalueCutoff 0.5, BH; top 10 per direction) on Hallmark + GO-MF + c2 canonical pathways, not fGSEA. The legend label "Reactome pathways" covers KEGG, PID and BIOCARTA too.
8. **MA x-axis** is aggregated over all cells of the dataset.
9. **Gene sets:** the Crick-DB tables correspond to MSigDB h.all v6.1, c5.mf v5.2 and c2.cp v5.2 (1329 sets). These are read from `reference_data/mysigdb_20170330` and mapped to mouse with the Ensembl release-89 HGNC→MGI table (`GENESET_SOURCE=gmt2017`, default). `GENESET_SOURCE=msigdbr` uses the current release instead, which gives approximate results.
10. **Cell-cycle genes:** the Crick-DB mouse lists are replaced by Seurat `cc.genes` converted to title case.
11. **Manual edits:** the published panels carry post-export edits (enlarged genes, S100a9 highlight, axis titles, Supp 4L recolouring).

See `methods_errata_workflow_A.md` (saved separately as an artifact) for the suggested Methods and legend corrections.
