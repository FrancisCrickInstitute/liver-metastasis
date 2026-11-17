#!/usr/bin/env bash
# Crick NEMO environment for running this repo inside the apptainer image
# r450.python310.ubuntu.22.04 (R 4.5.0 + python 3.10). Sourced by the job scripts.
# Def file: https://github.com/decusInLabore/singularityInstance/blob/main/definition_files/r450.python310.ubuntu.22.04.def
ml Singularity/3.6.4

REPO=${REPO:?set REPO to the repository root}
# ==== USER SETTINGS — adapt these paths to your system (or export them before sbatch) ====
# IMG        apptainer image built from env/r450.python310.ubuntu.22.04.v3.def
# RLIB_ROOT  root of the R library with the analysis packages (env/install_r_packages.R)
# VENV       python venv used for the notebooks (rpy2, nbconvert)
# SCRATCH    writable folder for caches and temporary files
IMG=${IMG:-/nemo/lab/rouhanif/home/users/boeings/singularity_images/r450.python310.ubuntu.22.04.V3.singularity.image/r450.python310.ubuntu.22.04.v3.sif}
RLIB_ROOT=${RLIB_ROOT:-/nemo/lab/rouhanif/home/users/boeings/R}
VENV=${VENV:-/nemo/lab/rouhanif/home/users/boeings/venv/single_cell_venv_310}
SCRATCH=${SCRATCH:-/nemo/stp/babs/working/boeings/projects/reference_data}
# ==== end of user settings ===============================================================

# Pin the R library to the R-4.5 platform layout (batch jobs do not get renv's expansion).
export R_LIBS_USER="$RLIB_ROOT/library/"
export R_LIBS="$RLIB_ROOT/library/linux-ubuntu-jammy/R-4.5/x86_64-pc-linux-gnu"
export RENV_PATHS_CACHE="$RLIB_ROOT/cache"

export XDG_CACHE_HOME="$SCRATCH/.cache" MPLCONFIGDIR="$SCRATCH/.mplconfig"
export TMPDIR="${TMPDIR:-$SCRATCH/.tmp}"
mkdir -p "$XDG_CACHE_HOME" "$MPLCONFIGDIR" "$TMPDIR"

export OMP_NUM_THREADS=${SLURM_CPUS_PER_TASK:-1} OPENBLAS_NUM_THREADS=${SLURM_CPUS_PER_TASK:-1} MKL_NUM_THREADS=${SLURM_CPUS_PER_TASK:-1}

# /nemo and /camp are the same filesystem; bind both so the working directory resolves.
SING="singularity exec --bind /nemo:/nemo --bind /camp:/camp $IMG"
export SING IMG VENV
