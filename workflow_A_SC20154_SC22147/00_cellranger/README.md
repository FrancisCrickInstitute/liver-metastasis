# 00_cellranger — raw data processing as run

| item | value |
|---|---|
| software | 10x Genomics CellRanger **6.1.2** (`ml CellRanger/6.1.2`; martian v4.0.6) |
| reference | `refdata-gex-mm10-2020-A` |
| command | `cellranger count --id=<limsID> --transcriptome=<ref> --fastqs=<flowcell dirs> --sample=<limsID>` (16 cores, 7 GB/core, SLURM) |
| run date | 2022-09-06 |
| outputs used | `<CELLRANGER_DIR>/<limsID>/outs/filtered_feature_bc_matrix` |

Files:
- `cellranger_commands_as_run.sh`: verbatim copy of the commands file in the project.
- `cellranger_samplesheet_as_run.csv`: sample ↔ limsID ↔ flowcell table, with metrics copied from each `outs/metrics_summary.csv`.

Note: LEE4902A1 (LiverNormalM1R2) is a low-quality library: ~749 estimated cells, median ~182 genes.
