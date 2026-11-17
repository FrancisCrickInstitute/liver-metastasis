#!/usr/bin/env bash
## CellRanger multi AS RUN for SC23400 (Flex / fixed RNA profiling, probe-based), 2024-01-12/13.
## Source: the run's _cmdline and _versions files (FASTQ_files/LEE6634A1/)
## Version: cellranger-7.2.0 (martian v4.0.11)
## Reference: /nemo/svc/reference/Genomics/10x/10x_transcriptomes/refdata-gex-mm10-2020-A
## Probe set: Chromium_Mouse_Transcriptome_Probe_Set_v1.0_mm10-2020-A.csv
## Config (copied from the ASF QC run LEE6634A1.txt; local run used the FASTQ copy under
##   /nemo/stp/sequencing/outputs/babs/data/sahaie/rebecca.lee/SC23400/primary_data/231218_A01366_0496_BHVWMJDSX7/fastq/):
##   see LEE6634A1.multi_config.csv in this folder (= outs/config.csv of the run).
## Output used downstream: outs/per_sample_outs/<sample_id>/count/sample_filtered_feature_bc_matrix/
## NOTE (as run): executed via the HPC module system, not inside the r450 container.

set -euo pipefail
OUT_PARENT=${OUT_PARENT:-$PWD}   # run directory (must NOT be inside the source projects)
cd "$OUT_PARENT"
sbatch --time=72:00:00 -c 16 --mem-per-cpu=7000 -o CR.SC23400.slurm \
  --wrap "ml CellRanger/7.2.0; cellranger multi --id=LEE6634A1 --csv=$(dirname "$0")/LEE6634A1.multi_config.csv"
