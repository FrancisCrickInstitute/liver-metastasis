# Workflow C: scanpy panels (4434, 4T1 and CT26 models)
Notebooks for the published panels made in scanpy rather than Seurat: the 4434
neutrophil and cancer cell panels from SC20154 + SC22147 and SC23400, and the
4T1 / CT26 panels from SC24170 (GSE347365). Each notebook makes one panel or a
small group of panels that share data.

## Panels

| Panel | Notebook | Data |
|---|---|---|
| Fig 4G | `notebooks/fig_4G_4434_neutrophil_dotplot.ipynb` | GSE317705 |
| Fig 5K | `notebooks/fig_5K_cancer_cell_dotplot.ipynb` | GSE317705, GSE347365 |
| Supp 8A–C | `notebooks/fig_S8A_B_C_Il6_violin.ipynb` | GSE317705, GSE347365 |
| Supp 9E, 11E | `notebooks/fig_S9E_S11E_spleen_BM_UMAP.ipynb` | GSE317706 |
| Supp 10B–D | `notebooks/fig_S10B_C_D_neutrophil_dotplots.ipynb` | GSE317705, GSE347365 |
| Supp 10E–F, 11A–D | `notebooks/fig_S10E_F_S11A_B_C_D_neutrophil_UMAP.ipynb` | GSE317705, GSE347365 |

## Input data

| Accession | Dataset |
|---|---|
| GSE317705 | SC20154 + SC22147, 4434 |
| GSE317706 | SC23400, 4434 spleen / bone marrow neutrophils |
| GSE347365 | SC24170, 4T1 and CT26 |

## Conventions
- Dotplots are not scaled per gene.
- Each panel has its own color scale.

## Additional info
- Axis labels, plot titles and arrows were added by hand for clarity after figure export.
- Code was tidied after the figures were made and checked to reproduce the figures.
- Integration, clustering and cell type annotation were performed on a larger dataset containing additional models which are not included in this publication.