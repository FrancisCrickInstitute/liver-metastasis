## config.R — single configuration for workflow_A_SC20154_SC22147
## All original data are READ-ONLY inputs. Every output goes to OUT_DIR / WORK_DIR, outside the repo.
## Override any path with an environment variable of the same name.

.env <- function(name, default) { v <- Sys.getenv(name, ""); if (nzchar(v)) v else default }

## ==== USER SETTINGS — adapt these paths to your system ==================================
## Each value can also be set as an environment variable of the same name.
## DATA_ROOT          folder that contains the original project folder(s) (read-only inputs)
## PROJECT_DIR        original project folder: CellRanger output (FASTQ_files/), saved objects and tables
## REFERENCE_DATA_DIR reference files: MSigDB 2017 GMT collections and the Ensembl release-89 gene table
DATA_ROOT          <- .env("DATA_ROOT",          "/nemo/stp/babs/working/boeings/projects/sahaie/rebecca.lee")
PROJECT_DIR        <- .env("PROJECT_DIR",        file.path(DATA_ROOT, "506_mouse_liver_single_cell_SC20154_plus_SC22147"))
REFERENCE_DATA_DIR <- .env("REFERENCE_DATA_DIR", "/nemo/stp/babs/working/boeings/projects/reference_data")
## ==== end of user settings (all other paths below are derived from these) ===============

## ---- Original (read-only) locations ------------------------------------------
CELLRANGER_DIR <- .env("CELLRANGER_DIR", file.path(PROJECT_DIR, "FASTQ_files"))

## ---- Original saved intermediates (used by the 'saved_intermediate' tier) ----
## Seurat objects (15 GB / 8.8 GB). Only meta.data and UMAP are read; the original UMAP/clusters
## derive from the 2022 Seurat-4 rPCA integration and are identical in V4 and V5 objects.
ORIG_SEURAT_V5      <- .env("ORIG_SEURAT_V5",      file.path(PROJECT_DIR, "workdir/SC22147.SeuratV5.obj.Rds"))  # saveRDS, Seurat v5
ORIG_SEURAT_V4      <- .env("ORIG_SEURAT_V4",      file.path(PROJECT_DIR, "workdir/SC22147.SeuratV4.Robj"))     # save(OsC), Seurat v4
## Full merged DGE table written 2026-07-18 by the Seurat-5 analysis (contains the 2026 columns, e.g.
## contrast_10_*_DGE_CD8_Met_vs_LivNorm and contrast_23_*_DGE_Neut_LivMetM3_vs_scM3, plus the
## 2023 Seurat-4 columns contrast_5_*_DGE_Neutrophil_SubcutNL_vs_Met / contrast_8_*_DGE_Neut_SubcutnoLiver_vs_Subcut)
DGE_TABLE_V5_FULL   <- .env("DGE_TABLE_V5_FULL",   file.path(PROJECT_DIR, "html_local/report_tables/DGE.result.table.txt"))
## Seurat-4 2023 DGE table (May 2023 run; numerically identical DGE to the 2023-08-31 run behind Fig 4E/4F)
DGE_TABLE_S4_2023   <- .env("DGE_TABLE_S4_2023",   file.path(PROJECT_DIR, "workdir/html_local/report_tables/SC22147.DGE.table.xlsx"))
## Seurat-4 Oct-2024 rework, full per-comparison sheets (source of Supp 7C)
DGE_TABLE_S4_2024   <- .env("DGE_TABLE_S4_2024",   file.path(PROJECT_DIR, "workdir/html_local/report_tables/SC22147.DGE.table.V1.xlsx"))
## V5 2026 enrichment results (all terms, both directions; source of Supp 4L)
ENR_TABLE_V5_2026   <- .env("ENR_TABLE_V5_2026",   file.path(PROJECT_DIR, "html_local/report_tables/SC22147.DGE.cat.enrichment.table.DGE_Seurat_V5.dev.xlsx"))
## Fig 4E/4F: the 2023-08-31 enrichment table was not saved; the bar values were digitised from the
## original vector figures (sources listed in the tsv).
ENR_DIGITISED_2023  <- .env("ENR_DIGITISED_2023",  "reference_values/enrichment_digitised_V20230831.tsv")

## ---- Gene sets as used then (read-only reference copies) ----------------------
## The hallmark / GO-MF / c2 canonical pathway collections used at the time correspond to these MSigDB
## files (c2.cp v5.2 has exactly 1329 sets), mapped to mouse with the Ensembl release-89 MGI<->HGNC table.
MSIGDB_GMT_DIR <- .env("MSIGDB_GMT_DIR", file.path(REFERENCE_DATA_DIR, "mysigdb_20170330"))
GENE_TABLE_R89 <- .env("GENE_TABLE_R89",
  file.path(REFERENCE_DATA_DIR, "gene_id_annotation_files/20171206.release-89.mm.ENSMUSG.mgi.entrez.uniprot.description.hgnc.table.txt"))
GENESET_SOURCE <- .env("GENESET_SOURCE", "gmt2017")   # "gmt2017" (as run) | "msigdbr" (current release)

## ---- Repo-internal design tables (imported, never re-derived) ----------------
DESIGN_DIR      <- .env("DESIGN_DIR", "design")
SAMPLES_TSV     <- file.path(DESIGN_DIR, "samples.tsv")
CLUSTERS_TSV    <- file.path(DESIGN_DIR, "clusters.tsv")
COMPARISONS_TSV <- file.path(DESIGN_DIR, "dge_comparisons.tsv")

## ---- Outputs (never inside PROJECT_DIR or the repo's tracked folders) ---------
OUT_DIR  <- .env("OUT_DIR",  "output/figures/")   # figure PDFs
WORK_DIR <- .env("WORK_DIR", "output/work/")      # intermediate objects/tables of the recompute tier
## Which path the fig_*.qmd files use: "saved_intermediate" (redraw published panel from original
## saved tables) or "recompute" (use WORK_DIR outputs of 01-05).
REPRODUCE_PATH <- .env("REPRODUCE_PATH", "saved_intermediate")
## Annotated object used by step 04 (override to resume from an earlier run's step-03 output)
ANNOTATED_RDS  <- .env("ANNOTATED_RDS", file.path(WORK_DIR, "03_annotated.rds"))

## ---- Analysis parameters AS RUN ----------------------------------------------
N_PCS            <- 30      # PCs for integration anchors, PCA, UMAP, neighbours
N_VAR_FEATURES   <- 2000
CLUSTER_RES      <- 0.4
VARS_TO_REGRESS  <- "CC_Difference"   # S.Score - G2M.Score, partial cell-cycle regression
INTEGRATION      <- "rpca"            # >= 10 samples -> rPCA anchors (as run)
K_FILTER         <- 200
RANDOM_SEED      <- 42                # ggrepel / UMAP seed (original seeds unknown)

## Safety: refuse to write into the original project, except under PROJECT_DIR/workdir (sanctioned output area)
.allowed_out <- function(p) {
  p <- normalizePath(p, mustWork = FALSE); proj <- normalizePath(PROJECT_DIR, mustWork = FALSE)
  !startsWith(p, proj) || startsWith(p, normalizePath(file.path(PROJECT_DIR, "workdir"), mustWork = FALSE))
}
stopifnot(.allowed_out(OUT_DIR), .allowed_out(WORK_DIR))
dir.create(OUT_DIR,  recursive = TRUE, showWarnings = FALSE)
## Plain Rscript (purl) runs have no display: send on-screen prints to a null device
if (!interactive() && !isTRUE(getOption("knitr.in.progress"))) grDevices::pdf(NULL)
dir.create(WORK_DIR, recursive = TRUE, showWarnings = FALSE)
