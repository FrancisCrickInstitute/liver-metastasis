# liver-metastasis — single-cell code supplement

Code supplement for the mouse single-cell RNA-seq panels of
**Lee et al., "Splenic production of immature neutrophils drives systemic resistance to checkpoint inhibitors conferred by liver metastases"** (manuscript title; add the final citation and DOI on publication).

Every script reproduces one published panel (or a small group of panels that share data). Each step is a short Quarto file (`<workflow>/quarto/*.qmd`) with a matching Jupyter notebook (`<workflow>/notebooks/*.ipynb`, R code in rpy2 `%%R` cells); both run from the workflow folder, which holds the shared `config.R`, `R/functions.R` and `design/` tables. All panels were re-run and checked against the published figures inside the apptainer image **`r450.python310.ubuntu.22.04`** (R 4.5.0, python 3.10). Results are in [`docs/validation/`](docs/validation/).

## Workflows

```
CellRanger 6.1.2 (10 libraries)                 CellRanger multi 7.2.0 (Flex, 13 probe barcodes)
SC20154 + SC22147, 4434 melanoma, whole tissue  SC23400, 4434 melanoma, sorted spleen/BM neutrophils
        │                                                │
workflow_A_SC20154_SC22147/                       workflow_B_SC23400/
  01 QC + object build                              01 build SC23400 object (Harmony, sketch)
  02 rPCA integration, CC regression, clustering    02 subset neutrophil clusters (C1,C5,C10,C7)
  03 import expert cluster annotation               03 re-integrate / re-cluster neutrophils
  04 DGE (glmGamPoi)                                04 import expert cluster annotation
  05 over-representation (Hallmark, GO-MF, c2)      05 DGE (glmGamPoi)
        │                                           06 Hallmark over-representation
        ├─► Fig 4D   CD8+ volcano (LM vs naive liver)       │
        ├─► Fig 4E/F neutrophil pathway enrichment          ├─► Fig 6C/6E UMAPs (clusters, cell-cycle phase)
        ├─► Supp 4L  neutrophil pathway enrichment          ├─► Fig 6D    cluster % per spleen condition
        └─► Supp 7C  neutrophil MA plot (LM vs SC)          ├─► Fig 6F / Supp 7B neutrotime dot plots
                                                            ├─► Fig 7A / Supp 7A MA plots (spleen / BM)
                                                            ├─► Supp 6D  neutrotime dot plot by cluster
                                                            └─► Supp 6F  Hallmark bar plot
```

Folder layout of each workflow: `quarto/` (Quarto sources and `_quarto.yml` book), `notebooks/` (the same code as Jupyter notebooks), plus shared `config.R`, `R/`, `design/`, `00_cellranger/` and `README_workflow.md`. The repository also has `env/` (container definition and setup), `slurm/` (batch runners), `tools/` (nbstripout filter) and `docs/` (panel index, errata, validation reports).

The full panel → script → validation table is [`docs/panel_index.csv`](docs/panel_index.csv). Each workflow folder has a `README_workflow.md` with the inputs and outputs of every step. Single-cell panels in the article that are **not** covered here are listed in [`docs/panels_not_in_repo.md`](docs/panels_not_in_repo.md): scanpy analyses of the 4T1/CT26 models and the human datasets.

## Two ways to run every figure

| switch | value | what happens |
|---|---|---|
| `REPRODUCE_PATH` (A) / `REPRO_MODE` (B) | `saved_intermediate` (default) | Redraws the panel from the original saved analysis results (Seurat object metadata/UMAP, DGE and enrichment tables). This reproduces the published panels. |
| | `recompute` | Uses the objects and tables written by the numbered analysis steps (`01_…` → `0N_…`), i.e. the full analysis from the CellRanger output. |

The recompute was validated too. Workflow A gives DGE identical to the saved tables (log2FC within 6×10⁻⁶, identical DEG sets). Workflow B gives logFC r = 0.95–0.98 and the same Hallmark terms. Details are in `docs/validation/`.

Inputs are the original data locations, set in the **USER SETTINGS** block at the top of each workflow's `config.R` (`DATA_ROOT`, project folders, reference data); every other path is derived from these. Batch settings (container image, R library, venv) are in the USER SETTINGS block of `slurm/lib/preamble.sh`. All values can also be given as environment variables. Inputs are read-only. Outputs go to `OUT_DIR` / `WORK_DIR` (environment variables, default `output/`, git-ignored).

## Running

**Environment.** apptainer image built from [`env/r450.python310.ubuntu.22.04.v3.def`](env/r450.python310.ubuntu.22.04.v3.def), a verbatim copy of the definition file of the validated image. [`env/README.md`](env/README.md) explains how to build the image and install the R packages (`env/install_r_packages.R`).
Validated with R 4.5.0, Seurat 5.5.0, SeuratObject 5.4.0, harmony 2.0.5, glmGamPoi 1.14.3, clusterProfiler 4.16.0, msigdbr 26.1.0, ggplot2 4.0.3, ggrepel 0.9.8 and knitr 1.51. Package lists are in each workflow's `packages.txt`.

**Interactively.** Open a notebook from `<workflow>/notebooks/` in Jupyter with the `single_cell_venv_310` kernel inside the container. The first cells check the environment, initialise rpy2 and set the parameters.

**On the Crick HPC (Slurm).** Run from the repo root:

```bash
# figures via Quarto sources (knitr::purl + Rscript; no quarto CLI needed)
sbatch --export=ALL,REPO=$PWD,WF=workflow_B_SC23400,RUN_DIR=/path/to/new_run,REPRO=saved_intermediate \
       --output=/path/to/logs/%x.%j.out slurm/render_figures.sh
# figures via the Jupyter notebooks
sbatch --export=ALL,REPO=$PWD,WF=workflow_A_SC20154_SC22147,RUN_DIR=/path/to/new_run \
       --output=/path/to/logs/%x.%j.out slurm/run_notebooks.sh
# full recompute: STEPS="01_….qmd 02_….qmd … fig_….qmd" REPRO=recompute (needs ~200 GB RAM for workflow A)
```

Both runners copy the workflow folder into `RUN_DIR` first, so executed notebooks and rendered output never end up in the repository. `slurm/preflight.sh` checks the container's R and packages.

## Notebooks and git

Notebooks are committed **without outputs** (code only). `.gitattributes` routes `*.ipynb` through an [nbstripout](https://github.com/kynan/nbstripout) filter. After cloning, run once:

```bash
sh tools/setup_nbstripout.sh     # needs nbstripout (pip install nbstripout) in the venv, on PATH or as python3 -m
```

The filter is `required`, so git refuses to commit notebooks if nbstripout is unavailable.

## Raw data and processing

| dataset | libraries | CellRanger | reference | GEO |
|---|---|---|---|---|
| SC20154 + SC22147 (whole tissue: naive liver, non-involved liver, LM, SC met with/without LM; 2 experiments) | LEE1122A2–A6, LEE4902A1–A5 | 6.1.2 `count` | refdata-gex-mm10-2020-A | *accession to be added* |
| SC23400 (sorted neutrophils, spleen + bone marrow; naive / SC / LM) | LEE6634A1 (Flex, probe barcodes) | 7.2.0 `multi` | mm10-2020-A + Chromium Mouse Transcriptome Probe Set v1.0 | *accession to be added* |

The exact commands used are in each workflow's `00_cellranger/`. Cluster annotation was done by a domain expert and is imported from `design/*.tsv`, not re-derived.

## Differences between Methods text and analysis as run

The scripts reproduce the analysis **as it was run**. Where that differs from the Methods text (for example per-batch mitochondrial cut-offs, 20 PCs and Harmony for SC23400, or cell-level glmGamPoi), the code says `# NOTE (as run)`. Suggested corrections are collected in [`docs/methods_errata.md`](docs/methods_errata.md).

## Licence

See [LICENSE](LICENSE).
