#!/usr/bin/env bash
#SBATCH --job-name=lm_preflight
#SBATCH --partition=ncpu
#SBATCH --time=00:15:00
#SBATCH --cpus-per-task=2
#SBATCH --mem=16G
# Check that the apptainer image provides R 4.5, quarto and every package the workflows need.
# Usage (from the repo root): sbatch --export=ALL,REPO=$PWD --output=<logdir>/%x.%j.out slurm/preflight.sh
set -euo pipefail
. "$REPO/slurm/lib/preamble.sh"
echo "image: $IMG"
$SING bash -c 'which quarto && quarto --version || echo "quarto CLI MISSING"'
$SING Rscript -e '
cat("R", as.character(getRversion()), "\n"); print(.libPaths())
pk <- c("Seurat","SeuratObject","harmony","Matrix","ggplot2","ggrepel","dplyr","tidyr","readr","readxl",
        "tibble","stringr","scales","msigdbr","future","quarto","rmarkdown","knitr","glmGamPoi","clusterProfiler")
v <- sapply(pk, function(p) tryCatch(as.character(packageVersion(p)), error=function(e) NA))
print(data.frame(package=pk, version=v), row.names=FALSE)
if (any(is.na(v))) { cat("MISSING:", paste(pk[is.na(v)], collapse=", "), "\n"); quit(status=1) }
cat("PREFLIGHT OK\n")'
