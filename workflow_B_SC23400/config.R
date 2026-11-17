## =============================================================================
## workflow_B_SC23400 - shared configuration
## Project: 4434 melanoma model, Flex-fixed FACS-sorted neutrophils from spleen
##          and bone marrow of naive, SC-metastasis and liver-metastasis (LM) mice.
## Source projects (READ-ONLY): 554 (SC23400 full object) -> 560 (neutrophil subset).
## Nothing in this workflow writes into PROJECT_554 / PROJECT_560.
## =============================================================================

## ==== USER SETTINGS — adapt these paths to your system ==================================
## Each value can also be set as an environment variable of the same name.
## DATA_ROOT    folder that contains the original project folders (read-only inputs)
## PROJECT_554  SC23400 full dataset: CellRanger multi output, reference signatures, neutrophil count matrices
## PROJECT_560  neutrophil subset: saved Seurat object, DGE and enrichment results
.env <- function(name, default) { v <- Sys.getenv(name, ""); if (nzchar(v)) v else default }
DATA_ROOT   <- .env("DATA_ROOT",   "/nemo/stp/babs/working/boeings/projects/sahaie/rebecca.lee")
PROJECT_554 <- .env("PROJECT_554", file.path(DATA_ROOT, "554_scRNAseq_Melanoma_Hepatocytes_SC23400"))
PROJECT_560 <- .env("PROJECT_560", file.path(DATA_ROOT, "560_scRNAseq_Neutrophil_subclustering_of_554_Melanoma_Hepatocytes_SC23400"))
## ==== end of user settings (all other paths below are derived from these) ===============

## --- raw input (CellRanger multi 7.2.0, Flex probe-based) --------------------
CELLRANGER_DIR <- file.path(PROJECT_554, "FASTQ_files/LEE6634A1/outs/per_sample_outs")
# per sample: <CELLRANGER_DIR>/<sample_id>/count/sample_filtered_feature_bc_matrix/

## --- reference gene sets (neutrotime / Xie / Pittet) -------------------------
REF_SIGNATURES <- file.path(PROJECT_554, "refdata/SC23400.mm.reference.signatures.txt")

## --- ORIGINAL saved intermediates (tier b: "reproduce-published") ------------
## 560 Seurat object: metadata holds sampleName, clusterName, clusterColor, Phase,
## UMAP_1/UMAP_2. File re-saved 2026-06-03; cluster x sample counts verified identical
## to the 2024 report table (15,259 cells).
SAVED_SEURAT_560   <- file.path(PROJECT_560, "workdir/subsetneutroSC23400.SeuratV5.obj.Rds")
## saved S4 results object; attr(Obio, "dataTableList")$DGE_table = full glmGamPoi results
## (all 9 comparisons; columns contrast_<k>_logFC_/padj_/lg10p_<name>, add_MA_cts_MA_Avg_<name>)
SAVED_OBIO_560     <- file.path(PROJECT_560, "data/biologic_active_object/subsetneutroSC23400.bioLOGIC.Robj")
SAVED_ENRICH_XLSX  <- file.path(PROJECT_560, "html_local/report_tables/subsetneutroSC23400.DGE.cat.enrichment.table.DGE.dev.xlsx")
SAVED_CELLCOUNT_XLSX <- file.path(PROJECT_560, "html_local/report_tables/subsetneutroSC23400_All_cell_number_cluster_sample_table.xlsx")
## per-sample raw count matrices of 554 clusters C1,C5,C10,C7 (input of 560)
SAVED_NEUTRO_MATRIX_DIR <- file.path(PROJECT_554, "basedata")   # input_<sample>_C1C5C10C7.txt
## 554 full object (seurat_clusters used for the subset)
SAVED_SEURAT_554   <- file.path(PROJECT_554, "workdir/SC23400.SeuratV5.obj.Rds")


## --- run-time switches ---------------------------------------------------------
## REPRO_MODE: "saved_intermediate" (default; redraw from the original intermediates)
##             "recompute"          (use objects/tables produced by steps 01-06 in WORK_DIR)
REPRO_MODE <- Sys.getenv("REPRO_MODE", "saved_intermediate")
OUT_DIR    <- Sys.getenv("OUT_DIR",  "output/figures")   # figure PDFs
WORK_DIR   <- Sys.getenv("WORK_DIR", "output/work")      # recomputed objects/tables
## 03: which neutrophil count matrices to start from: "original" (554 basedata txt) or "recomputed" (step 02)
NEUTRO_INPUT <- Sys.getenv("NEUTRO_INPUT", "original")

dir.create(OUT_DIR,  recursive = TRUE, showWarnings = FALSE)
dir.create(WORK_DIR, recursive = TRUE, showWarnings = FALSE)

## Safety: refuse to write into the read-only source projects
stopifnot(!startsWith(normalizePath(OUT_DIR,  mustWork = FALSE), normalizePath(PROJECT_554, mustWork = FALSE)))
stopifnot(!startsWith(normalizePath(OUT_DIR,  mustWork = FALSE), normalizePath(PROJECT_560, mustWork = FALSE)))
stopifnot(!startsWith(normalizePath(WORK_DIR, mustWork = FALSE), normalizePath(PROJECT_554, mustWork = FALSE)))
stopifnot(!startsWith(normalizePath(WORK_DIR, mustWork = FALSE), normalizePath(PROJECT_560, mustWork = FALSE)))

## --- analysis parameters AS RUN (554 + 560 sc.design.file.csv) ---------------
N_PCS        <- 20     # NOTE (as run): Methods say 30 PCs; singleCellSeuratNpcs4PCA = 20
CLUSTER_RES  <- 0.2    # singleCellClusterParameter
N_SKETCH_MAX <- 50000
VARS_TO_REGRESS <- NULL  # NOTE (as run): vars.to.regress empty; Methods describe partial CC regression
NEUTRO_CLUSTERS_554 <- c(1, 5, 10, 7)   # 554 seurat_clusters C1, C5, C10, C7
MIN_CELLS_PER_SAMPLE_SUBSET <- 200      # as run: samples with <= 200 cells skipped (LMLB)

## recomputed object/table locations (written by steps 01-06)
RECOMP_SEURAT_554 <- file.path(WORK_DIR, "SC23400.recomputed.rds")
RECOMP_NEUTRO_MATRICES <- file.path(WORK_DIR, "neutro_C1C5C10C7_counts.rds")
RECOMP_SEURAT_560 <- file.path(WORK_DIR, "subsetneutroSC23400.recomputed.rds")
RECOMP_DGE_DIR    <- file.path(WORK_DIR, "dge")
RECOMP_ENRICH_DIR <- file.path(WORK_DIR, "enrichment")
