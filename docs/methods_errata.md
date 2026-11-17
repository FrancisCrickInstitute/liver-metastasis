# Suggested corrections to Methods and figure legends

Found while tracing the published panels back to the analysis as run. These are proposals for the authors.

## Workflow A — SC20154 + SC22147 (whole tissue)

### Methods

1. **CellRanger version and reference.** Add "CellRanger 6.1.2, mouse reference refdata-gex-mm10-2020-A".
2. **Software versions.** The text gives Seurat 5.0.0 / R 4.3.1 / glmGamPoi 1.12.2. That is true only for Fig 4D and Supp 4L.
   Fig 4E, Fig 4F and Supp 7C were produced with R 4.0.3, Seurat 4.0.5, glmGamPoi 1.2.0 and clusterProfiler 3.18.1.
   Suggested: "Clustering, integration and initial DGE used Seurat 4.0.5 (R 4.0.3, glmGamPoi 1.2.0); later DGE used Seurat 5.0.0 (R 4.3.1, glmGamPoi 1.12.2)." Alternatively, regenerate 4E/4F/S7C in one version.
3. **Mitochondrial filter.** The text says >12.5 % for all cells. As run: 12.5 % for the SC20154 libraries and 10 % for the SC22147 libraries. Upper limit 10,000 features.
4. **Integration.** Not mentioned in the text. Add: "Samples were log-normalised and integrated with Seurat reciprocal-PCA anchors (30 dimensions). The cell-cycle score difference (S − G2M) was regressed out during scaling; clusters were identified with the Louvain algorithm at resolution 0.4 on 30 PCs."
5. **Cluster annotation.** Add: "Clusters were annotated by a domain expert" (25 clusters).
6. **DGE.** glmGamPoi was applied to single cells. The pseudobulk argument held a unique label per cell, so no sample-level aggregation happened.
   Suggested wording: "Differential expression between conditions within a cluster was tested at the single-cell level with glmGamPoi (quasi-likelihood test, Benjamini–Hochberg FDR)."
7. **Pathway enrichment.** Add: "Genes with FDR < 0.05 and |log2FC| > 2 SD (Fig 4E/F) or any log2FC (Supp 4L) were tested for over-representation (hypergeometric test, clusterProfiler::enricher, BH) in MSigDB Hallmark, GO Molecular Function and c2 canonical pathways. The 10 most significant terms per direction are shown."

### Legends

8. **Fig 4D.** "n=2 experiments" is not accurate for the naive group. Because of a sample-key typo (`CD8pos_LiverNormalM1R`), only LiverNormalM1R1 was used; LiverNormalM1R2 has 38 CD8 cells and a poor library.
   Either state "naive liver: 1 sample" or recompute with both samples.
   Also add "red/blue = FDR < 0.05 with positive/negative log2FC; values capped at ±10".
9. **Fig 4E/F and Supp 4L.**
   - "Reactome pathways" should read "MSigDB canonical pathways (Reactome, KEGG, PID, BioCarta)". The panels include PID_INTEGRIN1, KEGG_ANTIGEN_PROCESSING, BIOCARTA_PPARA, LYM, GCR and MONOCYTE.
   - State the bar direction, e.g. "bars to the right are enriched among genes up in SC metastases".
   - Supp 4L: "n=2 experiments" is correct (LiverMetM3R1/R2 vs SubcutM3R1/R2).
10. **Supp 7C.** "n=5 biological replicates" is wrong: the comparison is LiverMetM3R1/R2 vs SubcutNoLiverMetM2R1/R2, i.e. 2 samples per group, 1 per experiment. SubcutNoLiverMetM2R2 contributes only 3 neutrophils.
    The comparison is with SC metastases **without** LM present (SC-only mice).
    MA axis: "log10 average intensity" is computed over all cells in the dataset.
    Colours: |log2FC| > 2 SD and FDR < 0.05.
11. **Supp 5K.** No generating code was found for this panel; please confirm how it was produced.
12. **Software and figure provenance.** Published panels were edited after export (font sizes, S100a9 highlight, recolouring of Supp 4L). This is acceptable but could be mentioned in the figure-preparation statement.

## Workflow B — SC23400 (spleen / bone-marrow neutrophils)

| # | Current text | As run | Suggested correction |
|---|---|---|---|
| 1 | "mitochondrial gene percentages of higher than 12.5%" | per-sample cut-offs 10 % (BM, naive spleen) and 15 % (LM spleen, SC spleen) | "...higher than 10% (bone marrow, naive spleen) or 15% (spleens of tumour-bearing mice)..." |
| 2 | "the first 30 PCA dimensions were included" | 20 PCs; Harmony on the PCA, UMAP on 20 Harmony dims | "...the first 20 Harmony-corrected PCA dimensions..." and mention Harmony integration by sample |
| 3 | "a partial cell-cycle regression to equalize all G2M and S-phase differences was performed" | no cell-cycle variable regressed in the saved objects; CC_Difference regression was only applied to a temporary copy during QC | delete for this dataset, or state that no cell-cycle regression was applied to the neutrophil data |
| 4 | (not stated) integration/clustering | Seurat 5 sketch workflow (LeverageScore sketch; 554: 19,059 cells, 560: all cells), Harmony (per sample), Louvain resolution 0.2, ProjectData to all cells; neutrophil subset = 554 clusters C1, C5, C10, C7, re-integrated and re-clustered | add one sentence describing subsetting and re-clustering |
| 5 | Fig 6C/6E legend: splenic neutrophils | UMAPs contain all six samples (spleen and bone marrow) | "Neutrophils from spleen and bone marrow (naive, SC, LM)" or replace with spleen-only UMAPs |
| 6 | Supp 6D legend: splenic neutrophils | dot plot by cluster uses all cells (spleen and bone marrow) | "neutrophils from spleen and bone marrow" |
| 7 | "n=5 biological replicates" (6F, Supp 6D/F, Supp 7B) | one Flex sample per condition/tissue (CellRanger config: one sample_id per condition; spleens with 2 probe barcodes) | clarify "pooled from n=5 mice per group, sequenced as one sample" (if correct) |
| 8 | "Single-cell differential gene expression analyses were conducted with glmGamPoi" | glmGamPoi `glm_gp` + `test_de`, cells as replicates (pseudobulk label unique per cell), BH padj < 0.05, no fold-change threshold | add test, threshold and that cells were treated as observations |
| 9 | Supp 6F "Hallmark pathway analysis" | over-representation (hypergeometric, clusterProfiler::enricher) of padj<0.05 up and down genes separately against MSigDB Hallmarks; bars = signed -log10 FDR, top 10 per direction | state the method in the legend/Methods |
| 10 | Fig 6F/Supp 7B gene lists | Lyz2 (first early neutrotime gene) present in the analysis output but removed in the figure; probe-set-absent genes (H2-d1, Malat1, Ftl1, Rps27, Ly6c2) not shown | mention gene list source and that Lyz2 is omitted, or restore it |
| 11 | Methods: Seurat 5.0.0, R 4.3.1 | consistent with the R 4.3.1 environment used; CellRanger multi 7.2.0, mm10-2020-A, Mouse Probe Set v1.0 not stated | add CellRanger version/reference/probe set |
| 12 | Supp Fig 6 lettering | PDF lettering shifted vs legend document (PDF P/Q = Cxcr2/Cxcr4/Sell/Cd101 dot plots) | align lettering |
| 13 | Fig 6D | values = per-sample % of 560 cluster counts (naive 0.4/4.0/76.7/18.8; SC 2.3/4.8/85.2/7.7; LM 10.4/29.8/43.6/16.2) | none (correct), but state cell numbers (1,619 / 5,161 / 863) |
