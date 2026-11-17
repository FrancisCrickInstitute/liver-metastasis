# 00 CellRanger (as run)

- Pipeline: `cellranger multi`, cellranger-7.2.0 (martian v4.0.11), run 2024-01-12 to 2024-01-13 (from the run's `_cmdline` and `_versions` files).
- Chemistry: 10x Flex (Fixed RNA Profiling). One GEX library `LEE6634A1` (flowcell 231218_A01366_0496_BHVWMJDSX7), 16 probe barcodes / 13 samples.
- Reference `refdata-gex-mm10-2020-A`; probe set `Chromium_Mouse_Transcriptome_Probe_Set_v1.0_mm10-2020-A.csv` (copy in `/nemo/stp/babs/working/boeings/projects/sahaie/rebecca.lee/554_scRNAseq_Melanoma_Hepatocytes_SC23400/refdata/`).
- Config: [LEE6634A1.multi_config.csv](LEE6634A1.multi_config.csv) (verbatim `outs/config.csv`). Command: [run_cellranger_multi.sh](run_cellranger_multi.sh).
- Outputs used: `/nemo/stp/babs/working/boeings/projects/sahaie/rebecca.lee/554_scRNAseq_Melanoma_Hepatocytes_SC23400/FASTQ_files/LEE6634A1/outs/per_sample_outs/<id>/count/sample_filtered_feature_bc_matrix/` for 3_LM_LB, 4_LM_BM, 5_LM_SP, 8_SC_BM, 9_SC_SP, 11_Norm_BM, 12_Norm_SP.

| sample_id | probe BC | CellRanger cells | median genes/cell |
|---|---|---|---|
| 3_LM_LB | BC003 | 7,787 | 172 |
| 4_LM_BM | BC004 | 7,390 | 175 |
| 5_LM_SP | BC005\|BC013 | 15,550 | 550 |
| 8_SC_BM | BC008 | 8,790 | 149 |
| 9_SC_SP | BC009\|BC014 | 13,855 | 835 |
| 11_Norm_BM | BC011 | 10,275 | 286 |
| 12_Norm_SP | BC012\|BC015 | 20,846 | 330 |

(from `metrics_summary.csv`). Other samples in the run (1_LM_SC, 2_LM_LM, 6_SC_SC, 7_SC_LB, 10_Norm_LB, 11_test-buffer) are not used here.
